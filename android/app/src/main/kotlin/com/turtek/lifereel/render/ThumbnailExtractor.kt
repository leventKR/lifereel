package com.turtek.lifereel.render

import android.graphics.Bitmap
import android.media.MediaMetadataRetriever
import com.turtek.lifereel.platform.ThumbnailRequest
import com.turtek.lifereel.platform.ThumbnailResult
import java.io.File
import java.io.FileOutputStream
import kotlin.math.max
import kotlin.math.roundToInt

object ThumbnailExtractor {
  fun extract(request: ThumbnailRequest): ThumbnailResult {
    val clip = File(request.clipPath)
    require(clip.exists()) { "Clip missing: ${request.clipPath}" }

    val output = File(request.outputPath)
    output.parentFile?.mkdirs()
    if (output.exists()) {
      output.delete()
    }

    val retriever = MediaMetadataRetriever()
    try {
      retriever.setDataSource(clip.absolutePath)
      val frame =
        retriever.getFrameAtTime(
          (request.atMs ?: 0L) * 1000L,
          MediaMetadataRetriever.OPTION_CLOSEST_SYNC,
        ) ?: throw IllegalStateException("No frame from ${clip.name}")

      val scaled = scaleToFit(frame, request.maxWidth.toInt(), request.maxHeight.toInt())
      if (scaled !== frame) {
        frame.recycle()
      }

      FileOutputStream(output).use { out ->
        val ok =
          scaled.compress(
            Bitmap.CompressFormat.JPEG,
            request.quality.toInt().coerceIn(40, 95),
            out,
          )
        require(ok) { "JPEG compress failed" }
      }
      val width = scaled.width
      val height = scaled.height
      scaled.recycle()
      return ThumbnailResult(
        outputPath = output.absolutePath,
        width = width.toLong(),
        height = height.toLong(),
      )
    } finally {
      retriever.release()
    }
  }

  private fun scaleToFit(source: Bitmap, maxWidth: Int, maxHeight: Int): Bitmap {
    if (source.width <= maxWidth && source.height <= maxHeight) {
      return source
    }
    val scale =
      minOf(
        maxWidth.toFloat() / source.width.toFloat(),
        maxHeight.toFloat() / source.height.toFloat(),
      )
    val w = max(1, (source.width * scale).roundToInt())
    val h = max(1, (source.height * scale).roundToInt())
    return Bitmap.createScaledBitmap(source, w, h, true)
  }
}
