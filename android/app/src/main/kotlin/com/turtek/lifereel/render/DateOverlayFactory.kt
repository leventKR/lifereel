package com.turtek.lifereel.render

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.BitmapOverlay
import androidx.media3.effect.OverlayEffect
import androidx.media3.effect.StaticOverlaySettings

@UnstableApi
object DateOverlayFactory {
  fun create(dateLabel: String): OverlayEffect {
    val bitmap = renderDateBitmap(dateLabel)
    val settings =
      StaticOverlaySettings.Builder()
        // Background NDC: (-1,-1) left-bottom, (1,1) right-top.
        .setBackgroundFrameAnchor(-0.92f, 0.88f)
        .setOverlayFrameAnchor(-1f, 1f)
        .setScale(0.35f, 0.35f)
        .build()
    val overlay = BitmapOverlay.createStaticBitmapOverlay(bitmap, settings)
    return OverlayEffect(listOf(overlay))
  }

  private fun renderDateBitmap(label: String): Bitmap {
    val paint =
      Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        textSize = 64f
        typeface = Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD)
        setShadowLayer(6f, 2f, 2f, Color.BLACK)
      }
    val padding = 24f
    val width = (paint.measureText(label) + padding * 2).toInt().coerceAtLeast(8)
    val height = (paint.textSize + padding * 2).toInt()
    val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    canvas.drawText(label, padding, padding + paint.textSize * 0.8f, paint)
    return bitmap
  }
}
