package com.turtek.lifereel.render

import android.media.AudioFormat
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMuxer
import android.util.Log
import java.io.BufferedInputStream
import java.io.File
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.PI
import kotlin.math.min
import kotlin.math.sin

/**
 * Copies the film video track and replaces audio.
 * Original PCM is ducked to 20% and mixed with the music bed.
 * Music shorter than the film loops; longer music is trimmed from [musicStartMs].
 * Music uses a cosine fade-in/out; a 25 ms edge fade sits on the full mix.
 */
class MusicMixer {
  data class MixResult(
    val outputPath: String,
    val elapsedMs: Long,
    val outputDurationUs: Long,
  )

  fun mix(
    filmPath: String,
    musicPath: String,
    outputPath: String,
    musicStartMs: Long = 0L,
  ): MixResult {
    val started = System.nanoTime()
    val film = File(filmPath)
    val music = File(musicPath)
    val output = File(outputPath)
    require(film.exists()) { "Film yok" }
    require(music.exists()) { "Music file missing" }
    output.parentFile?.mkdirs()
    if (output.exists()) output.delete()
    val tmp = File(output.parentFile, "${output.name}.tmp")
    if (tmp.exists()) tmp.delete()

    try {
      val videoUs = videoDurationUs(film)
      val filmCap =
        if (videoUs > 0) {
          ((videoUs * ClipContract.AUDIO_SAMPLE_RATE) / 1_000_000L).toInt().coerceAtLeast(1)
        } else {
          MAX_AUDIO_FRAMES
        }.coerceAtMost(MAX_AUDIO_FRAMES)
      val filmPcm = fitFrames(decodeToContract(film, filmCap), filmCap)
      val startMs = musicStartMs.coerceAtLeast(0L)
      val musicPcm = decodeToContract(music, filmPcm.size / 2, startMs)
      val mixed = mixPcm(filmPcm, musicPcm)
      val encoded = encodeAac(mixed)
      mux(film, encoded, tmp)
      if (output.exists()) output.delete()
      if (!tmp.renameTo(output)) {
        tmp.copyTo(output, overwrite = true)
        tmp.delete()
      }
      val durationUs = CodecFingerprint.durationUs(output)
      val elapsedMs = (System.nanoTime() - started) / 1_000_000L
      Log.i(TAG, "mix ${elapsedMs}ms startMs=$startMs durationUs=$durationUs -> ${output.name}")
      return MixResult(output.absolutePath, elapsedMs, durationUs)
    } catch (t: Throwable) {
      if (tmp.exists()) tmp.delete()
      if (output.exists()) output.delete()
      throw t
    }
  }

  private fun mixPcm(film: ShortArray, music: ShortArray): ShortArray {
    require(music.size >= 2) { "Music is too short" }
    val frames = film.size / 2
    val musicFrames = music.size / 2
    require(frames > 0 && musicFrames > 0) { "No audio to mix" }
    val edge = FADE_FRAMES.coerceAtLeast(1)
    val fadeIn = MUSIC_FADE_IN_FRAMES.coerceAtLeast(1).coerceAtMost(frames)
    val fadeOut =
      min(
        MUSIC_FADE_OUT_FRAMES,
        (frames * 0.25f).toInt(),
      ).coerceAtLeast(1).coerceAtMost(frames)
    val out = ShortArray(frames * 2)
    for (frame in 0 until frames) {
      var musicGain = 1f
      if (frame < fadeIn) {
        val t = frame.toFloat() / fadeIn
        musicGain = sin(t * PI / 2.0).toFloat()
      }
      val tail = frames - frame
      if (tail <= fadeOut) {
        val t = 1f - (tail - 1).coerceAtLeast(0).toFloat() / fadeOut
        val outGain = sin((1.0 - t.coerceIn(0f, 1f)) * PI / 2.0).toFloat()
        musicGain = min(musicGain, outGain)
      }
      var edgeGain = 1f
      if (frame < edge) edgeGain = frame.toFloat() / edge
      if (tail < edge) edgeGain = min(edgeGain, tail.toFloat() / edge)
      val mi = (frame % musicFrames) * 2
      val fi = frame * 2
      val mixedL = film[fi] * DUCK + music[mi] * musicGain
      val mixedR = film[fi + 1] * DUCK + music[mi + 1] * musicGain
      out[fi] = clamp(mixedL * edgeGain)
      out[fi + 1] = clamp(mixedR * edgeGain)
    }
    return out
  }

  private fun fitFrames(pcm: ShortArray, frames: Int): ShortArray {
    if (frames <= 0) return pcm
    val have = pcm.size / 2
    if (have == frames) return pcm
    val out = ShortArray(frames * 2)
    val n = minOf(have, frames) * 2
    if (n > 0) pcm.copyInto(out, endIndex = n)
    return out
  }

  private fun decodeToContract(
    file: File,
    maxOutFrames: Int,
    startMs: Long = 0L,
  ): ShortArray {
    val cap = maxOutFrames.coerceIn(1, MAX_AUDIO_FRAMES)
    val decoded = readPcmWav(file, cap, startMs) ?: decodeCodec(file, cap, startMs)
    require(decoded.samples.isNotEmpty()) { "Audio is empty: ${file.name}" }
    return toContractPcm(decoded, cap)
  }

  private data class Decoded(val samples: ShortArray, val sampleRate: Int, val channels: Int)

  private fun readPcmWav(file: File, maxOutFrames: Int, startMs: Long = 0L): Decoded? {
    BufferedInputStream(FileInputStream(file)).use { input ->
      val marker = ByteArray(12)
      if (input.read(marker) != 12) return null
      if (marker.decodeToString(0, 4) != "RIFF" || marker.decodeToString(8, 12) != "WAVE") {
        return null
      }
      var audioFormat = -1
      var channels = 0
      var rate = 0
      var bits = 0
      var data: ByteArray? = null
      while (true) {
        val idBytes = ByteArray(4)
        if (input.read(idBytes) != 4) break
        val id = idBytes.decodeToString()
        val size = readLeInt(input)
        if (size < 0) break
        when (id) {
          "fmt " -> {
            val fmt = ByteArray(size)
            readFully(input, fmt)
            if (fmt.size >= 16) {
              val bb = ByteBuffer.wrap(fmt).order(ByteOrder.LITTLE_ENDIAN)
              audioFormat = bb.short.toInt() and 0xFFFF
              channels = bb.short.toInt() and 0xFFFF
              rate = bb.int
              bits = if (fmt.size >= 16) {
                bb.int
                bb.short
                bb.short.toInt() and 0xFFFF
              } else {
                0
              }
            }
          }
          "data" -> {
            val ch = channels.coerceAtLeast(1)
            val skipFrames =
              if (rate > 0 && startMs > 0) {
                ((startMs * rate) / 1000L).toInt().coerceAtLeast(0)
              } else {
                0
              }
            val skipBytes = (skipFrames.toLong() * ch * 2).coerceAtMost(size.toLong()).toInt()
            if (skipBytes > 0) skipFully(input, skipBytes.toLong())
            val remaining = size - skipBytes
            val maxSource =
              if (rate > 0) {
                ((maxOutFrames.toLong() * rate) / ClipContract.AUDIO_SAMPLE_RATE).toInt() + 8
              } else {
                MAX_AUDIO_FRAMES
              }
            val maxBytes =
              (maxSource.toLong() * ch * 2).coerceAtMost(remaining.toLong()).toInt()
            data = ByteArray(maxBytes)
            if (maxBytes > 0) readFully(input, data)
            val rest = remaining - maxBytes
            if (rest > 0) skipFully(input, rest.toLong())
          }
          else -> skipFully(input, size.toLong())
        }
        if (size % 2 == 1) skipFully(input, 1)
      }
      if (data == null || data.isEmpty() || audioFormat != 1 || bits != 16 || channels <= 0 || rate <= 0) {
        return null
      }
      val shorts = ShortArray(data.size / 2)
      ByteBuffer.wrap(data).order(ByteOrder.LITTLE_ENDIAN).asShortBuffer().get(shorts)
      return Decoded(shorts, rate, channels)
    }
  }

  private fun decodeCodec(file: File, maxOutFrames: Int, startMs: Long = 0L): Decoded {
    val extractor = MediaExtractor()
    extractor.setDataSource(file.absolutePath)
    var decoder: MediaCodec? = null
    var started = false
    try {
      var track = -1
      var format: MediaFormat? = null
      for (i in 0 until extractor.trackCount) {
        val candidate = extractor.getTrackFormat(i)
        val mime = candidate.getString(MediaFormat.KEY_MIME) ?: continue
        if (mime.startsWith("audio/")) {
          track = i
          format = candidate
          break
        }
      }
      val audioFormat = format ?: error("Ses izi yok: ${file.name}")
      require(track >= 0)
      val mime = audioFormat.getString(MediaFormat.KEY_MIME) ?: error("Missing audio format")
      if (mime == MediaFormat.MIMETYPE_AUDIO_RAW) {
        return readRawTrack(extractor, track, audioFormat, maxOutFrames, startMs)
      }
      extractor.selectTrack(track)
      if (startMs > 0) {
        extractor.seekTo(startMs * 1000L, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
      }
      var sampleRate = audioFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
      var channels = audioFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
      val maxSource =
        ((maxOutFrames.toLong() * sampleRate) / ClipContract.AUDIO_SAMPLE_RATE).toInt() + 32
      val codec = MediaCodec.createDecoderByType(mime)
      decoder = codec
      codec.configure(audioFormat, null, null, 0)
      codec.start()
      started = true
      val samples = ShortList()
      var inDone = false
      var outDone = false
      var encoding = AudioFormat.ENCODING_PCM_16BIT
      val info = MediaCodec.BufferInfo()
      val deadline = System.nanoTime() + TIMEOUT_NS
      val startUs = startMs * 1000L
      while (!outDone) {
        if (System.nanoTime() > deadline) error("Audio decode timed out")
        if (!inDone) {
          val inIndex = codec.dequeueInputBuffer(10_000)
          if (inIndex >= 0) {
            val buf = codec.getInputBuffer(inIndex) ?: error("Decoder buffer unavailable")
            buf.clear()
            val size = extractor.readSampleData(buf, 0)
            if (size < 0) {
              codec.queueInputBuffer(inIndex, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM)
              inDone = true
            } else {
              val pts = extractor.sampleTime.coerceAtLeast(0L)
              codec.queueInputBuffer(inIndex, 0, size, pts, 0)
              extractor.advance()
            }
          }
        }
        when (val outIndex = codec.dequeueOutputBuffer(info, 10_000)) {
          MediaCodec.INFO_TRY_AGAIN_LATER -> Unit
          MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
            val outFormat = codec.outputFormat
            if (outFormat.containsKey(MediaFormat.KEY_SAMPLE_RATE)) {
              sampleRate = outFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
            }
            if (outFormat.containsKey(MediaFormat.KEY_CHANNEL_COUNT)) {
              channels = outFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
            }
            if (outFormat.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
              encoding = outFormat.getInteger(MediaFormat.KEY_PCM_ENCODING)
            }
          }
          else ->
            if (outIndex >= 0) {
              val buf = codec.getOutputBuffer(outIndex)
              val pts = info.presentationTimeUs
              val keep = startUs <= 0 || pts >= startUs - 20_000L
              if (buf != null && info.size > 0 && keep) {
                buf.position(info.offset)
                buf.limit(info.offset + info.size)
                buf.order(ByteOrder.LITTLE_ENDIAN)
                if (encoding == AudioFormat.ENCODING_PCM_FLOAT) {
                  val floats = buf.asFloatBuffer()
                  while (floats.hasRemaining()) {
                    samples.add(clamp(floats.get() * 32767f))
                  }
                } else {
                  val shorts = buf.asShortBuffer()
                  while (shorts.hasRemaining()) samples.add(shorts.get())
                }
              }
              val eos = info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0
              codec.releaseOutputBuffer(outIndex, false)
              val frames = if (channels > 0) samples.size / channels else 0
              if (eos || frames >= maxSource) outDone = true
            }
        }
      }
      return Decoded(samples.toArray(), sampleRate, channels)
    } finally {
      if (started) {
        try {
          decoder?.stop()
        } catch (e: Exception) {
          Log.w(TAG, "decoder stop", e)
        }
      }
      decoder?.release()
      extractor.release()
    }
  }

  private fun readRawTrack(
    extractor: MediaExtractor,
    track: Int,
    format: MediaFormat,
    maxOutFrames: Int,
    startMs: Long = 0L,
  ): Decoded {
    val sampleRate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE)
    val channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
    val encoding =
      if (format.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
        format.getInteger(MediaFormat.KEY_PCM_ENCODING)
      } else {
        AudioFormat.ENCODING_PCM_16BIT
      }
    val maxSource =
      ((maxOutFrames.toLong() * sampleRate) / ClipContract.AUDIO_SAMPLE_RATE).toInt() + 8
    extractor.selectTrack(track)
    if (startMs > 0) {
      extractor.seekTo(startMs * 1000L, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
    }
    val samples = ShortList()
    val buffer = ByteBuffer.allocate(256 * 1024).order(ByteOrder.LITTLE_ENDIAN)
    val startUs = startMs * 1000L
    while (samples.size / channels.coerceAtLeast(1) < maxSource) {
      buffer.clear()
      val size = extractor.readSampleData(buffer, 0)
      if (size < 0) break
      val pts = extractor.sampleTime
      if (startUs > 0 && pts < startUs - 20_000L) {
        extractor.advance()
        continue
      }
      buffer.position(0)
      buffer.limit(size)
      if (encoding == AudioFormat.ENCODING_PCM_FLOAT) {
        val floats = buffer.asFloatBuffer()
        while (floats.hasRemaining()) samples.add(clamp(floats.get() * 32767f))
      } else {
        val shorts = buffer.asShortBuffer()
        while (shorts.hasRemaining()) samples.add(shorts.get())
      }
      extractor.advance()
    }
    return Decoded(samples.toArray(), sampleRate, channels)
  }

  private fun toContractPcm(decoded: Decoded, maxOutFrames: Int): ShortArray {
    val channels = decoded.channels
    require(channels == 1 || channels == 2) { "Desteklenmeyen kanal: $channels" }
    require(decoded.sampleRate > 0) { "Missing sample rate" }
    val inFrames = decoded.samples.size / channels
    require(inFrames > 0) { "Audio is empty" }
    val outFrames =
      ((inFrames.toLong() * ClipContract.AUDIO_SAMPLE_RATE) / decoded.sampleRate)
        .toInt()
        .coerceIn(1, maxOutFrames)
    if (decoded.sampleRate == ClipContract.AUDIO_SAMPLE_RATE && channels == 2) {
      val even = if (decoded.samples.size % 2 == 0) decoded.samples else decoded.samples.copyOf(decoded.samples.size - 1)
      return if (even.size / 2 <= maxOutFrames) even else even.copyOf(maxOutFrames * 2)
    }
    val out = ShortArray(outFrames * 2)
    val last = inFrames - 1
    val samples = decoded.samples
    for (i in 0 until outFrames) {
      val src = i.toDouble() * decoded.sampleRate / ClipContract.AUDIO_SAMPLE_RATE
      val i0 = src.toInt().coerceIn(0, last)
      val i1 = (i0 + 1).coerceAtMost(last)
      val frac = (src - i0).toFloat()
      val l0 = samples[i0 * channels].toInt()
      val l1 = samples[i1 * channels].toInt()
      val rCh = if (channels == 2) 1 else 0
      val r0 = samples[i0 * channels + rCh].toInt()
      val r1 = samples[i1 * channels + rCh].toInt()
      out[i * 2] = lerp(l0, l1, frac)
      out[i * 2 + 1] = lerp(r0, r1, frac)
    }
    return out
  }

  private class EncodedAudio(val format: MediaFormat, val packets: List<Packet>)

  private class Packet(val data: ByteArray, val ptsUs: Long, val flags: Int)

  private fun encodeAac(pcm: ShortArray): EncodedAudio {
    require(pcm.size >= 4) { "Encode edilecek ses yok" }
    val encoder = MediaCodec.createEncoderByType(MediaFormat.MIMETYPE_AUDIO_AAC)
    var started = false
    try {
      val format =
        MediaFormat.createAudioFormat(
          MediaFormat.MIMETYPE_AUDIO_AAC,
          ClipContract.AUDIO_SAMPLE_RATE,
          ClipContract.AUDIO_CHANNEL_COUNT,
        ).apply {
          setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
          setInteger(MediaFormat.KEY_BIT_RATE, ClipContract.AUDIO_BITRATE)
          setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 256 * 1024)
        }
      encoder.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
      encoder.start()
      started = true
      val bytes = ByteBuffer.allocate(pcm.size * 2).order(ByteOrder.LITTLE_ENDIAN)
      bytes.asShortBuffer().put(pcm)
      bytes.position(0)
      bytes.limit(pcm.size * 2)
      val packets = ArrayList<Packet>()
      var outFormat: MediaFormat? = null
      var inDone = false
      var outDone = false
      var framesQueued = 0L
      val info = MediaCodec.BufferInfo()
      val deadline = System.nanoTime() + TIMEOUT_NS
      while (!outDone) {
        if (System.nanoTime() > deadline) error("Audio encode timed out")
        if (!inDone) {
          val inIndex = encoder.dequeueInputBuffer(10_000)
          if (inIndex >= 0) {
            val buf = encoder.getInputBuffer(inIndex) ?: error("Encoder buffer unavailable")
            buf.clear()
            val remaining = bytes.remaining()
            if (remaining == 0) {
              encoder.queueInputBuffer(
                inIndex,
                0,
                0,
                framesToUs(framesQueued),
                MediaCodec.BUFFER_FLAG_END_OF_STREAM,
              )
              inDone = true
            } else {
              val max = minOf(buf.capacity(), remaining)
              val n = max - (max % 4)
              require(n > 0) { "AAC buffer too small" }
              val dup = bytes.duplicate()
              dup.limit(bytes.position() + n)
              buf.put(dup)
              bytes.position(bytes.position() + n)
              val frames = n / 4
              val pts = framesToUs(framesQueued)
              framesQueued += frames
              val eos = bytes.remaining() == 0
              encoder.queueInputBuffer(
                inIndex,
                0,
                n,
                pts,
                if (eos) MediaCodec.BUFFER_FLAG_END_OF_STREAM else 0,
              )
              if (eos) inDone = true
            }
          }
        }
        when (val outIndex = encoder.dequeueOutputBuffer(info, 10_000)) {
          MediaCodec.INFO_TRY_AGAIN_LATER -> Unit
          MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> outFormat = encoder.outputFormat
          else ->
            if (outIndex >= 0) {
              val isConfig = info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG != 0
              val isEos = info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM != 0
              val outBuf = encoder.getOutputBuffer(outIndex)
              if (!isConfig && info.size > 0 && outBuf != null) {
                val data = ByteArray(info.size)
                outBuf.position(info.offset)
                outBuf.limit(info.offset + info.size)
                outBuf.get(data)
                val flags = info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG.inv()
                packets.add(Packet(data, info.presentationTimeUs.coerceAtLeast(0L), flags))
              }
              encoder.releaseOutputBuffer(outIndex, false)
              if (isEos) outDone = true
            }
        }
      }
      return EncodedAudio(outFormat ?: error("Missing AAC format"), packets)
    } finally {
      if (started) {
        try {
          encoder.stop()
        } catch (e: Exception) {
          Log.w(TAG, "encoder stop", e)
        }
      }
      encoder.release()
    }
  }

  private fun mux(film: File, audio: EncodedAudio, output: File) {
    val extractor = MediaExtractor()
    val muxer = MediaMuxer(output.absolutePath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    var started = false
    try {
      extractor.setDataSource(film.absolutePath)
      var videoTrack = -1
      for (i in 0 until extractor.trackCount) {
        val mime = extractor.getTrackFormat(i).getString(MediaFormat.KEY_MIME) ?: continue
        if (mime.startsWith("video/")) {
          videoTrack = i
          break
        }
      }
      require(videoTrack >= 0) { "Film has no video track" }
      val muxVideo = muxer.addTrack(extractor.getTrackFormat(videoTrack))
      val muxAudio = muxer.addTrack(audio.format)
      muxer.start()
      started = true
      extractor.selectTrack(videoTrack)
      val buffer = ByteBuffer.allocate(2 * 1024 * 1024)
      val info = MediaCodec.BufferInfo()
      while (true) {
        val size = extractor.readSampleData(buffer, 0)
        if (size < 0) break
        info.offset = 0
        info.size = size
        info.presentationTimeUs = extractor.sampleTime.coerceAtLeast(0L)
        info.flags = extractor.sampleFlags
        muxer.writeSampleData(muxVideo, buffer, info)
        extractor.advance()
      }
      val packetInfo = MediaCodec.BufferInfo()
      for (packet in audio.packets.sortedBy { it.ptsUs }) {
        val data = ByteBuffer.wrap(packet.data)
        packetInfo.offset = 0
        packetInfo.size = packet.data.size
        packetInfo.presentationTimeUs = packet.ptsUs
        packetInfo.flags = packet.flags
        muxer.writeSampleData(muxAudio, data, packetInfo)
      }
    } finally {
      extractor.release()
      if (started) {
        try {
          muxer.stop()
        } catch (e: Exception) {
          Log.w(TAG, "muxer stop", e)
        }
      }
      muxer.release()
    }
  }

  private fun videoDurationUs(file: File): Long {
    val extractor = MediaExtractor()
    try {
      extractor.setDataSource(file.absolutePath)
      for (i in 0 until extractor.trackCount) {
        val format = extractor.getTrackFormat(i)
        val mime = format.getString(MediaFormat.KEY_MIME) ?: continue
        if (mime.startsWith("video/") && format.containsKey(MediaFormat.KEY_DURATION)) {
          return format.getLong(MediaFormat.KEY_DURATION)
        }
      }
      return 0L
    } finally {
      extractor.release()
    }
  }

  private fun framesToUs(frames: Long): Long =
    frames * 1_000_000L / ClipContract.AUDIO_SAMPLE_RATE

  private fun lerp(a: Int, b: Int, t: Float): Short {
    val v = a + (b - a) * t
    return v.toInt().coerceIn(-32768, 32767).toShort()
  }

  private fun clamp(value: Float): Short =
    value.toInt().coerceIn(-32768, 32767).toShort()

  private fun readLeInt(input: BufferedInputStream): Int {
    val b0 = input.read()
    val b1 = input.read()
    val b2 = input.read()
    val b3 = input.read()
    if (b3 < 0) return -1
    return b0 or (b1 shl 8) or (b2 shl 16) or (b3 shl 24)
  }

  private fun readFully(input: BufferedInputStream, dest: ByteArray) {
    var off = 0
    while (off < dest.size) {
      val n = input.read(dest, off, dest.size - off)
      if (n < 0) error("Audio file is truncated")
      off += n
    }
  }

  private fun skipFully(input: BufferedInputStream, count: Long) {
    var left = count
    while (left > 0) {
      val skipped = input.skip(left)
      if (skipped <= 0) {
        if (input.read() < 0) return
        left -= 1
      } else {
        left -= skipped
      }
    }
  }

  private class ShortList {
    private var buf = ShortArray(64 * 1024)
    var size: Int = 0
      private set

    fun add(value: Short) {
      if (size == buf.size) {
        buf = buf.copyOf(buf.size * 2)
      }
      buf[size++] = value
    }

    fun toArray(): ShortArray = buf.copyOf(size)
  }

  companion object {
    private const val TAG = "MusicMixer"
    private const val DUCK = 0.2f
    private const val TIMEOUT_NS = 60_000_000_000L
    private const val MAX_AUDIO_FRAMES = ClipContract.AUDIO_SAMPLE_RATE * 120
    private const val MUSIC_FADE_IN_US = 400_000L
    private const val MUSIC_FADE_OUT_US = 2_500_000L
    private val FADE_FRAMES =
      (ClipContract.AUDIO_SAMPLE_RATE * ClipContract.FADE_DURATION_US / 1_000_000L).toInt()
    private val MUSIC_FADE_IN_FRAMES =
      (ClipContract.AUDIO_SAMPLE_RATE * MUSIC_FADE_IN_US / 1_000_000L).toInt()
    private val MUSIC_FADE_OUT_FRAMES =
      (ClipContract.AUDIO_SAMPLE_RATE * MUSIC_FADE_OUT_US / 1_000_000L).toInt()
  }
}
