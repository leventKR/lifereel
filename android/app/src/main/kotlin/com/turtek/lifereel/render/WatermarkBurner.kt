package com.turtek.lifereel.render

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.net.Uri
import android.util.Log
import androidx.media3.common.MediaItem
import androidx.media3.common.MimeTypes
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.BitmapOverlay
import androidx.media3.effect.OverlayEffect
import androidx.media3.effect.StaticOverlaySettings
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.Effects
import androidx.media3.transformer.Transformer
import java.io.File

/**
 * Burns a quiet "LifeReel" mark into the free-tier playback file.
 * Dry remux cache stays clean for year composition; only playback is marked.
 */
@UnstableApi
object WatermarkBurner {
  private const val TAG = "WatermarkBurner"

  fun apply(context: Context, input: File, output: File) {
    require(input.exists()) { "Filigran girdisi yok" }
    output.parentFile?.mkdirs()
    if (output.exists()) output.delete()
    val bitmap = textBitmap()
    val settings =
      StaticOverlaySettings.Builder()
        .setBackgroundFrameAnchor(0.82f, -0.88f)
        .setOverlayFrameAnchor(1f, -1f)
        .setScale(0.28f, 0.28f)
        .build()
    val overlay = BitmapOverlay.createStaticBitmapOverlay(bitmap, settings)
    val effect = OverlayEffect(listOf(overlay))
    val edited =
      EditedMediaItem.Builder(MediaItem.fromUri(Uri.fromFile(input)))
        .setEffects(Effects(emptyList(), listOf(effect)))
        .build()
    val transformer =
      Transformer.Builder(context.applicationContext)
        .setVideoMimeType(MimeTypes.VIDEO_H264)
        .setAudioMimeType(MimeTypes.AUDIO_AAC)
        .build()
    try {
      TransformerAwait.export(transformer, edited, output.absolutePath)
      Log.i(TAG, "watermark -> ${output.name}")
    } catch (t: Throwable) {
      if (output.exists()) output.delete()
      throw t
    }
  }

  private fun textBitmap(): Bitmap {
    val paint =
      Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        textSize = 72f
        typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
        alpha = 160
        setShadowLayer(4f, 0f, 2f, Color.BLACK)
      }
    val label = "LifeReel"
    val width = (paint.measureText(label) + 48f).toInt().coerceAtLeast(8)
    val height = 120
    val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    canvas.drawText(label, 24f, 78f, paint)
    return bitmap
  }
}
