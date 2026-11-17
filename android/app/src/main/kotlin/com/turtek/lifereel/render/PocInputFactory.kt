package com.turtek.lifereel.render

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.net.Uri
import androidx.media3.common.MediaItem
import androidx.media3.common.util.UnstableApi
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import androidx.media3.transformer.Effects
import com.turtek.lifereel.platform.PreparePocInputsResult
import java.io.File
import java.io.FileOutputStream

@UnstableApi
class PocInputFactory(
  private val context: Context,
) {
  fun prepare(): PreparePocInputsResult {
    val workDir = File(context.cacheDir, "lifereel_poc").apply {
      if (exists()) {
        deleteRecursively()
      }
      mkdirs()
    }
    val inputs = File(workDir, "inputs").apply { mkdirs() }
    val silentWav = File(workDir, "silent_1s.wav")
    SilentWavWriter.write(silentWav)

    val colors =
      listOf(
        0xFFE74C3C.toInt(),
        0xFF3498DB.toInt(),
        0xFF2ECC71.toInt(),
        0xFFF1C40F.toInt(),
        0xFF9B59B6.toInt(),
      )
    val photoPaths =
      colors.mapIndexed { index, color ->
        val file = File(inputs, "photo_$index.jpg")
        writeSolidJpeg(file, color, "P$index")
        file.absolutePath
      }

    val seedPhoto = File(inputs, "video_seed.jpg")
    writeSolidJpeg(seedPhoto, 0xFF1ABC9C.toInt(), "VID")
    val videoPath = File(inputs, "source_5s.mp4")
    encodeLongVideoFromImage(seedPhoto, silentWav, videoPath, durationMs = 5_000)

    return PreparePocInputsResult(
      photoPaths = photoPaths,
      videoPath = videoPath.absolutePath,
      workDir = workDir.absolutePath,
    )
  }

  private fun writeSolidJpeg(file: File, color: Int, label: String) {
    val bitmap = Bitmap.createBitmap(1080, 1920, Bitmap.Config.ARGB_8888)
    val canvas = Canvas(bitmap)
    canvas.drawColor(color)
    val paint =
      Paint(Paint.ANTI_ALIAS_FLAG).apply {
        this.color = Color.WHITE
        textSize = 120f
        textAlign = Paint.Align.CENTER
      }
    canvas.drawText(label, 540f, 960f, paint)
    FileOutputStream(file).use { out ->
      bitmap.compress(Bitmap.CompressFormat.JPEG, 92, out)
    }
    bitmap.recycle()
  }

  private fun encodeLongVideoFromImage(
    image: File,
    silentWav: File,
    output: File,
    durationMs: Long,
  ) {
    if (output.exists()) {
      output.delete()
    }
    val imageItem =
      MediaItem.Builder()
        .setUri(Uri.fromFile(image))
        .setImageDurationMs(durationMs)
        .build()
    val editedImage =
      EditedMediaItem.Builder(imageItem)
        .setFrameRate(ClipContract.FRAME_RATE)
        .setEffects(Effects(emptyList(), emptyList()))
        .build()

    // Stretch silent audio by looping via longer duration WAV for source video.
    val longSilent = File(output.parentFile, "silent_${durationMs}ms.wav")
    SilentWavWriter.write(longSilent, durationMs = durationMs.toInt())
    val audioItem =
      MediaItem.Builder()
        .setUri(Uri.fromFile(longSilent))
        .build()
    val editedAudio =
      EditedMediaItem.Builder(audioItem)
        .setDurationUs(durationMs * 1_000)
        .setRemoveVideo(true)
        .build()

    val videoSequence = EditedMediaItemSequence.withVideoFrom(listOf(editedImage))
    val audioSequence = EditedMediaItemSequence.withAudioFrom(listOf(editedAudio))
    val composition = Composition.Builder(videoSequence, audioSequence).build()
    val transformer = ClipContract.buildTransformer(context)
    TransformerAwait.export(transformer, composition, output.absolutePath)
  }
}
