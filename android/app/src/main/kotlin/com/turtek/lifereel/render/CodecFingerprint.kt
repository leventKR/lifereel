package com.turtek.lifereel.render

import android.media.MediaExtractor
import android.media.MediaFormat
import android.util.Log
import com.turtek.lifereel.platform.CodecFingerprintDto
import java.io.File
import java.security.MessageDigest

data class CodecFingerprint(
  val videoMime: String,
  val width: Int,
  val height: Int,
  val audioMime: String,
  val sampleRate: Int,
  val channelCount: Int,
  val csd0Hash: String,
  val profileLevel: String?,
) {
  fun compatibleWith(other: CodecFingerprint): Boolean =
    videoMime == other.videoMime &&
      width == other.width &&
      height == other.height &&
      audioMime == other.audioMime &&
      sampleRate == other.sampleRate &&
      channelCount == other.channelCount &&
      csd0Hash == other.csd0Hash

  fun toDto(): CodecFingerprintDto =
    CodecFingerprintDto(
      videoMime = videoMime,
      width = width.toLong(),
      height = height.toLong(),
      audioMime = audioMime,
      sampleRate = sampleRate.toLong(),
      channelCount = channelCount.toLong(),
      csd0Hash = csd0Hash,
      profileLevel = profileLevel,
    )

  companion object {
    private const val TAG = "CodecFingerprint"

    fun fromFile(file: File): CodecFingerprint {
      val extractor = MediaExtractor()
      try {
        extractor.setDataSource(file.absolutePath)
        var videoFormat: MediaFormat? = null
        var audioFormat: MediaFormat? = null
        for (i in 0 until extractor.trackCount) {
          val format = extractor.getTrackFormat(i)
          val mime = format.getString(MediaFormat.KEY_MIME) ?: continue
          when {
            mime.startsWith("video/") && videoFormat == null -> videoFormat = format
            mime.startsWith("audio/") && audioFormat == null -> audioFormat = format
          }
        }
        requireNotNull(videoFormat) { "Missing video track in ${file.name}" }
        requireNotNull(audioFormat) { "Missing audio track in ${file.name}" }

        val videoMime = videoFormat.getString(MediaFormat.KEY_MIME)!!
        val audioMime = audioFormat.getString(MediaFormat.KEY_MIME)!!
        val width = videoFormat.getInteger(MediaFormat.KEY_WIDTH)
        val height = videoFormat.getInteger(MediaFormat.KEY_HEIGHT)
        val sampleRate = audioFormat.getInteger(MediaFormat.KEY_SAMPLE_RATE)
        val channelCount = audioFormat.getInteger(MediaFormat.KEY_CHANNEL_COUNT)
        val csd0 = videoFormat.getByteBuffer("csd-0")
        val csd0Hash = hashBuffer(csd0)
        val profileLevel =
          try {
            if (videoFormat.containsKey(MediaFormat.KEY_PROFILE) &&
              videoFormat.containsKey(MediaFormat.KEY_LEVEL)
            ) {
              "${videoFormat.getInteger(MediaFormat.KEY_PROFILE)}/${videoFormat.getInteger(MediaFormat.KEY_LEVEL)}"
            } else {
              null
            }
          } catch (e: Exception) {
            Log.w(TAG, "profile/level unavailable", e)
            null
          }

        return CodecFingerprint(
          videoMime = videoMime,
          width = width,
          height = height,
          audioMime = audioMime,
          sampleRate = sampleRate,
          channelCount = channelCount,
          csd0Hash = csd0Hash,
          profileLevel = profileLevel,
        )
      } finally {
        extractor.release()
      }
    }

    fun hasVideoAndAudio(file: File): Pair<Boolean, Boolean> {
      val extractor = MediaExtractor()
      try {
        extractor.setDataSource(file.absolutePath)
        var video = false
        var audio = false
        for (i in 0 until extractor.trackCount) {
          val mime = extractor.getTrackFormat(i).getString(MediaFormat.KEY_MIME) ?: continue
          if (mime.startsWith("video/")) video = true
          if (mime.startsWith("audio/")) audio = true
        }
        return video to audio
      } finally {
        extractor.release()
      }
    }

    fun durationUs(file: File): Long {
      val extractor = MediaExtractor()
      try {
        extractor.setDataSource(file.absolutePath)
        var max = 0L
        for (i in 0 until extractor.trackCount) {
          val format = extractor.getTrackFormat(i)
          if (format.containsKey(MediaFormat.KEY_DURATION)) {
            max = maxOf(max, format.getLong(MediaFormat.KEY_DURATION))
          }
        }
        return max
      } finally {
        extractor.release()
      }
    }

    private fun hashBuffer(buffer: java.nio.ByteBuffer?): String {
      if (buffer == null) return "none"
      val bytes = ByteArray(buffer.remaining())
      val dup = buffer.asReadOnlyBuffer()
      dup.get(bytes)
      val digest = MessageDigest.getInstance("SHA-256").digest(bytes)
      return digest.joinToString("") { "%02x".format(it) }.take(16)
    }
  }
}
