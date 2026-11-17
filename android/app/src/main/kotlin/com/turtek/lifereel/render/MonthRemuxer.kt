package com.turtek.lifereel.render

import android.content.Context
import android.media.MediaCodec
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMuxer
import android.net.Uri
import android.util.Log
import androidx.media3.common.MediaItem
import androidx.media3.common.util.UnstableApi
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import com.turtek.lifereel.platform.RemuxRequest
import com.turtek.lifereel.platform.RemuxResult
import java.io.File
import java.nio.ByteBuffer

@UnstableApi
class MonthRemuxer(
  private val context: Context,
) {
  /**
   * [slotsUs] (one per clip) places clips back to back with those exact lengths
   * and trims anything past each slot. Without it: 1s grid, or real file
   * durations when [variableDuration].
   */
  fun remux(
    request: RemuxRequest,
    variableDuration: Boolean = false,
    slotsUs: List<Long>? = null,
  ): RemuxResult {
    val started = System.nanoTime()
    val clips = request.clipPaths.map { File(it) }
    require(clips.isNotEmpty()) { "No clips to remux" }
    val slots = slotsUs?.takeIf { it.size == clips.size }
    clips.forEach { require(it.exists()) { "Missing clip: ${it.absolutePath}" } }

    val output = File(request.outputPath)
    output.parentFile?.mkdirs()
    if (output.exists()) {
      output.delete()
    }

    val fingerprints = clips.map { CodecFingerprint.fromFile(it) }
    val first = fingerprints.first()
    val compatible = fingerprints.all { it.compatibleWith(first) }
    var useFallback = request.forceFallback || !compatible

    if (useFallback) {
      Log.i(TAG, "Using Transformer fallback (force=${request.forceFallback}, compatible=$compatible)")
      fallbackEncode(clips, output)
    } else {
      try {
        remuxCopy(clips, output, variableDuration, slots)
      } catch (t: Throwable) {
        Log.w(TAG, "remuxCopy failed: ${t.message}, falling back to Transformer export", t)
        if (output.exists()) {
          output.delete()
        }
        fallbackEncode(clips, output)
        useFallback = true
      }
    }

    val durationUs = CodecFingerprint.durationUs(output)
    val elapsedMs = ((System.nanoTime() - started) / 1_000_000L).toInt()
    return RemuxResult(
      outputPath = output.absolutePath,
      elapsedMs = elapsedMs.toLong(),
      usedFallback = useFallback,
      outputDurationUs = durationUs,
    )
  }

  private fun remuxCopy(
    clips: List<File>,
    output: File,
    variableDuration: Boolean,
    slots: List<Long>?,
  ) {
    val muxer = MediaMuxer(output.absolutePath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
    var videoTrack = -1
    var audioTrack = -1
    var started = false
    var cursorUs = 0L
    val lastPtsByTrack = mutableMapOf<Int, Long>()

    try {
      clips.forEachIndexed { index, clip ->
        val durationUs =
          when {
            slots != null -> slots[index].coerceAtLeast(1L)
            variableDuration -> CodecFingerprint.durationUs(clip).coerceAtLeast(1L)
            else -> ClipContract.DURATION_US
          }
        val sequential = slots != null || variableDuration
        val offsetUs = if (sequential) cursorUs else index * ClipContract.DURATION_US
        val extractor = MediaExtractor()
        extractor.setDataSource(clip.absolutePath)
        try {
          var localVideo = -1
          var localAudio = -1
          for (t in 0 until extractor.trackCount) {
            val format = extractor.getTrackFormat(t)
            val mime = format.getString(MediaFormat.KEY_MIME) ?: continue
            when {
              mime.startsWith("video/") -> localVideo = t
              mime.startsWith("audio/") -> localAudio = t
            }
          }
          require(localVideo >= 0 && localAudio >= 0) { "Clip missing tracks: ${clip.name}" }

          if (!started) {
            videoTrack = muxer.addTrack(extractor.getTrackFormat(localVideo))
            audioTrack = muxer.addTrack(extractor.getTrackFormat(localAudio))
            muxer.start()
            started = true
          }

          copyTrack(
            extractor = extractor,
            trackIndex = localVideo,
            muxerTrack = videoTrack,
            muxer = muxer,
            offsetUs = offsetUs,
            maxPtsUs = durationUs,
            skipCodecConfig = index > 0,
            isAudio = false,
            lastPtsByTrack = lastPtsByTrack,
          )
          copyTrack(
            extractor = extractor,
            trackIndex = localAudio,
            muxerTrack = audioTrack,
            muxer = muxer,
            offsetUs = offsetUs,
            maxPtsUs = durationUs,
            skipCodecConfig = index > 0,
            isAudio = true,
            lastPtsByTrack = lastPtsByTrack,
          )
          if (sequential) {
            cursorUs += durationUs
          }
        } finally {
          extractor.release()
        }
      }
    } finally {
      if (started) {
        try {
          muxer.stop()
        } catch (t: Throwable) {
          Log.w(TAG, "muxer.stop() error: ${t.message}")
          throw t
        } finally {
          try {
            muxer.release()
          } catch (t: Throwable) {
            Log.w(TAG, "muxer.release() error: ${t.message}")
          }
        }
      } else {
        try {
          muxer.release()
        } catch (t: Throwable) {
          Log.w(TAG, "muxer.release() error: ${t.message}")
        }
      }
    }
  }

  private fun copyTrack(
    extractor: MediaExtractor,
    trackIndex: Int,
    muxerTrack: Int,
    muxer: MediaMuxer,
    offsetUs: Long,
    maxPtsUs: Long,
    skipCodecConfig: Boolean,
    isAudio: Boolean,
    lastPtsByTrack: MutableMap<Int, Long>,
  ) {
    extractor.selectTrack(trackIndex)
    extractor.seekTo(0L, MediaExtractor.SEEK_TO_CLOSEST_SYNC)
    val buffer = ByteBuffer.allocate(2 * 1024 * 1024)
    val info = MediaCodec.BufferInfo()
    while (true) {
      val size = extractor.readSampleData(buffer, 0)
      if (size < 0) {
        break
      }
      val pts = extractor.sampleTime
      val flags = extractor.sampleFlags
      if (pts < 0L) {
        break
      }
      if (pts >= maxPtsUs) {
        if (isAudio) {
          // AAC timestamps are monotonic; stop reading at or beyond clip boundary.
          break
        } else {
          extractor.advance()
          continue
        }
      }
      if (skipCodecConfig && (flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG) != 0) {
        extractor.advance()
        continue
      }

      val lastPts = lastPtsByTrack[muxerTrack] ?: -1L
      val calculatedPts = pts + offsetUs
      // Guarantee strictly increasing presentation timestamps to satisfy MPEG4Writer
      val finalPts = if (lastPts >= 0L && calculatedPts <= lastPts) lastPts + 1L else calculatedPts
      lastPtsByTrack[muxerTrack] = finalPts

      info.offset = 0
      info.size = size
      info.presentationTimeUs = finalPts
      info.flags = flags
      muxer.writeSampleData(muxerTrack, buffer, info)
      extractor.advance()
    }
    extractor.unselectTrack(trackIndex)
  }

  private fun fallbackEncode(clips: List<File>, output: File) {
    val edited =
      clips.map { file ->
        EditedMediaItem.Builder(
          MediaItem.Builder().setUri(Uri.fromFile(file)).build(),
        ).build()
      }
    val sequence = EditedMediaItemSequence.withAudioAndVideoFrom(edited)
    val composition =
      Composition.Builder(sequence)
        .setHdrMode(Composition.HDR_MODE_TONE_MAP_HDR_TO_SDR_USING_MEDIACODEC)
        .build()
    val transformer = ClipContract.buildTransformer(context)
    TransformerAwait.export(transformer, composition, output.absolutePath)
  }

  companion object {
    private const val TAG = "MonthRemuxer"
  }
}
