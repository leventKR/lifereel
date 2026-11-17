package com.turtek.lifereel.render

import android.content.Context
import androidx.media3.common.MimeTypes
import androidx.media3.common.util.UnstableApi
import androidx.media3.transformer.DefaultEncoderFactory
import androidx.media3.transformer.Transformer
import androidx.media3.transformer.VideoEncoderSettings

/** Shared encode contract for every normalized 1-second lego clip. */
@UnstableApi
object ClipContract {
  const val WIDTH = 1080
  const val HEIGHT = 1920
  const val FRAME_RATE = 30
  const val DURATION_US = 1_000_000L
  const val DURATION_MS = 1_000L
  const val VIDEO_BITRATE = 12_000_000
  const val AUDIO_BITRATE = 128_000
  const val AUDIO_SAMPLE_RATE = 48_000
  const val AUDIO_CHANNEL_COUNT = 2
  const val FADE_DURATION_US = 25_000L
  const val OUTPUT_DURATION_TOLERANCE_US = 50_000L
  const val MIN_DURATION_MS = 500L
  const val MAX_DURATION_MS = 5_000L

  /** Snaps a requested clip length to whole frames: 1200 ms → 36 frames → 1200 ms. */
  fun snapDurationMs(requested: Long): Long {
    val clamped = requested.coerceIn(MIN_DURATION_MS, MAX_DURATION_MS)
    val frames = (clamped * FRAME_RATE + 500L) / 1_000L
    return frames * 1_000L / FRAME_RATE
  }

  fun buildTransformer(context: Context): Transformer {
    val videoSettings =
      VideoEncoderSettings.Builder()
        .setBitrate(VIDEO_BITRATE)
        .build()
    val encoderFactory =
      DefaultEncoderFactory.Builder(context.applicationContext)
        .setRequestedVideoEncoderSettings(videoSettings)
        .setEnableFallback(true)
        .build()
    return Transformer.Builder(context.applicationContext)
      .setEncoderFactory(encoderFactory)
      .setVideoMimeType(MimeTypes.VIDEO_H264)
      .setAudioMimeType(MimeTypes.AUDIO_AAC)
      .build()
  }
}
