package com.turtek.lifereel.render

import android.content.Context
import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.media.MediaMetadataRetriever
import android.util.Log
import androidx.exifinterface.media.ExifInterface
import java.io.File
import java.io.FileOutputStream

/**
 * Bakes EXIF / decoder orientation into upright pixels so Media3 image
 * export does not leave device-dependent 90° rotations in the 1s clip.
 */
object OrientationFix {
  private const val TAG = "OrientationFix"
  private const val MAX_SIDE = 2560

  fun uprightImage(context: Context, input: File): File {
    if (!input.exists()) return input
    return try {
      val bitmap = decodeUpright(input) ?: return input
      val dir = File(context.cacheDir, "lifereel_orient").also { it.mkdirs() }
      val out = File(dir, "${input.nameWithoutExtension}_up.jpg")
      if (out.exists()) out.delete()
      FileOutputStream(out).use { stream ->
        bitmap.compress(Bitmap.CompressFormat.JPEG, 92, stream)
      }
      bitmap.recycle()
      // Strip any leftover orientation tag so downstream treats pixels as upright.
      try {
        ExifInterface(out.absolutePath).apply {
          setAttribute(
            ExifInterface.TAG_ORIENTATION,
            ExifInterface.ORIENTATION_NORMAL.toString(),
          )
          saveAttributes()
        }
      } catch (e: Exception) {
        Log.w(TAG, "exif write skipped", e)
      }
      Log.i(TAG, "upright ${input.name} -> ${out.name} ${bitmapSize(out)}")
      out
    } catch (t: Throwable) {
      Log.w(TAG, "upright failed for ${input.name}, using original", t)
      input
    }
  }

  /** Video display rotation degrees (0/90/180/270). Media3 usually applies this. */
  fun videoRotationDegrees(path: String): Int {
    val retriever = MediaMetadataRetriever()
    return try {
      retriever.setDataSource(path)
      val raw = retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)
      (raw?.toIntOrNull() ?: 0).let { deg ->
        val n = ((deg % 360) + 360) % 360
        if (n in listOf(0, 90, 180, 270)) n else 0
      }
    } catch (e: Exception) {
      Log.w(TAG, "video rotation unread", e)
      0
    } finally {
      retriever.release()
    }
  }

  private fun decodeUpright(file: File): Bitmap? {
    val source = ImageDecoder.createSource(file)
    return ImageDecoder.decodeBitmap(source) { decoder, info, _ ->
      decoder.isMutableRequired = false
      decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
      val w = info.size.width
      val h = info.size.height
      val maxSide = maxOf(w, h)
      if (maxSide > MAX_SIDE) {
        val scale = MAX_SIDE.toFloat() / maxSide.toFloat()
        decoder.setTargetSize(
          (w * scale).toInt().coerceAtLeast(1),
          (h * scale).toInt().coerceAtLeast(1),
        )
      }
    }
  }

  private fun bitmapSize(file: File): String {
    return try {
      val bounds = android.graphics.BitmapFactory.Options().apply { inJustDecodeBounds = true }
      android.graphics.BitmapFactory.decodeFile(file.absolutePath, bounds)
      "${bounds.outWidth}x${bounds.outHeight}"
    } catch (_: Exception) {
      "?"
    }
  }
}
