package com.turtek.lifereel.render

import android.content.Context
import android.media.MediaExtractor
import android.media.MediaFormat
import android.net.Uri
import android.util.Log
import androidx.media3.common.Effect
import androidx.media3.common.MediaItem
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.Presentation
import androidx.media3.effect.ScaleAndRotateTransformation
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import androidx.media3.transformer.Effects
import java.io.File

/**
 * Ensures the normalized clip has upright 1080×1920 pixels and no leftover
 * rotation metadata that Flutter video_player may ignore (looks landscape).
 */
@UnstableApi
object PortraitBaker {
  private const val TAG = "PortraitBaker"

  fun bakeIfNeeded(context: Context, file: File) {
    if (!file.exists()) return
    val (width, height) = videoSize(file) ?: return
    val rotation = OrientationFix.videoRotationDegrees(file.absolutePath)
    val alreadyPortrait =
      width == ClipContract.WIDTH &&
        height == ClipContract.HEIGHT &&
        rotation == 0
    if (alreadyPortrait) return
    // Portrait coded size with no rotation tag — good enough for Flutter.
    if (height > width && rotation == 0) return

    Log.i(TAG, "bake ${file.name} ${width}x$height rot=$rotation")
    val tmp = File(file.parentFile, "${file.nameWithoutExtension}_portrait.tmp.mp4")
    if (tmp.exists()) tmp.delete()

    val effects = mutableListOf<Effect>()
    // True landscape pixels (no display rotation): turn into portrait first.
    if (width > height && rotation == 0) {
      effects +=
        ScaleAndRotateTransformation.Builder()
          .setRotationDegrees(90f)
          .build()
    }
    effects +=
      Presentation.createForWidthAndHeight(
        ClipContract.WIDTH,
        ClipContract.HEIGHT,
        Presentation.LAYOUT_SCALE_TO_FIT_WITH_CROP,
      )

    val mediaItem = MediaItem.fromUri(Uri.fromFile(file))
    val edited =
      EditedMediaItem.Builder(mediaItem)
        .setEffects(Effects(emptyList(), effects))
        .build()
    val sequence = EditedMediaItemSequence.withAudioAndVideoFrom(listOf(edited))
    val composition =
      Composition.Builder(sequence)
        .setHdrMode(Composition.HDR_MODE_TONE_MAP_HDR_TO_SDR_USING_MEDIACODEC)
        .build()
    val transformer = ClipContract.buildTransformer(context)
    try {
      TransformerAwait.export(transformer, composition, tmp.absolutePath)
      if (!tmp.exists() || tmp.length() < 1000L) {
        throw IllegalStateException("Portrait bake produced empty file")
      }
      if (file.exists()) file.delete()
      if (!tmp.renameTo(file)) {
        tmp.copyTo(file, overwrite = true)
        tmp.delete()
      }
      val (nw, nh) = videoSize(file) ?: (0 to 0)
      Log.i(
        TAG,
        "baked ${file.name} -> ${nw}x$nh rot=${OrientationFix.videoRotationDegrees(file.absolutePath)}",
      )
    } catch (t: Throwable) {
      Log.e(TAG, "portrait bake failed", t)
      if (tmp.exists()) tmp.delete()
    }
  }

  private fun videoSize(file: File): Pair<Int, Int>? {
    val extractor = MediaExtractor()
    return try {
      extractor.setDataSource(file.absolutePath)
      for (i in 0 until extractor.trackCount) {
        val format = extractor.getTrackFormat(i)
        val mime = format.getString(MediaFormat.KEY_MIME) ?: continue
        if (!mime.startsWith("video/")) continue
        val w = format.getInteger(MediaFormat.KEY_WIDTH)
        val h = format.getInteger(MediaFormat.KEY_HEIGHT)
        return w to h
      }
      null
    } catch (e: Exception) {
      Log.w(TAG, "video size unread", e)
      null
    } finally {
      extractor.release()
    }
  }
}
