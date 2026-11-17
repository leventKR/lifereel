package com.turtek.lifereel.render

import android.content.Context
import android.net.Uri
import android.util.Log
import androidx.media3.common.Effect
import androidx.media3.common.MediaItem
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.Presentation
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.EditedMediaItemSequence
import androidx.media3.transformer.Effects
import com.turtek.lifereel.platform.NormalizeRequest
import com.turtek.lifereel.platform.NormalizeResult
import java.io.File

@UnstableApi
class NormalizePipeline(
  private val context: Context,
  /** Silent 48 kHz stereo WAV of exactly the given length in ms. */
  private val silentWavFor: (Long) -> File,
) {
  fun normalize(request: NormalizeRequest): NormalizeResult {
    val started = System.nanoTime()
    val output = File(request.outputPath)
    output.parentFile?.mkdirs()
    if (output.exists()) {
      output.delete()
    }

    val previousId = request.previousEffectId?.toInt()
    val choice = EffectSelector.select(request.dayId, previousId)
    val durationMs = ClipContract.snapDurationMs(request.durationMs)
    val effects = buildEffects(choice, request.dateLabel, durationMs * 1_000L)
    val temps = mutableListOf<File>()

    try {
      val transformer = ClipContract.buildTransformer(context)
      if (request.isPhoto) {
        val paths =
          buildList {
            add(request.inputPath)
            request.extraPhotoPaths?.let { addAll(it) }
          }.take(5)
        val upright =
          paths.map { path ->
            val fixed = OrientationFix.uprightImage(context, File(path))
            if (fixed.absolutePath != path) temps.add(fixed)
            fixed.absolutePath
          }
        exportPhotos(transformer, upright, output, effects, durationMs)
      } else {
        exportVideo(transformer, request.inputPath, request.startMs, output, effects, durationMs)
      }
      // Bake upright 1080×1920 pixels so players that ignore rotation look correct.
      PortraitBaker.bakeIfNeeded(context, output)
    } finally {
      temps.forEach { file ->
        if (file.exists()) file.delete()
      }
    }

    val (hasVideo, hasAudio) = CodecFingerprint.hasVideoAndAudio(output)
    require(hasVideo) { "Normalized clip missing video track: ${output.name}" }
    require(hasAudio) { "Normalized clip missing audio track: ${output.name}" }

    val fingerprint = CodecFingerprint.fromFile(output)
    val durationUs = CodecFingerprint.durationUs(output)
    val elapsedMs = ((System.nanoTime() - started) / 1_000_000L).toInt()

    return NormalizeResult(
      outputPath = output.absolutePath,
      elapsedMs = elapsedMs.toLong(),
      effectId = choice.motion.id.toLong(),
      hasVideoTrack = hasVideo,
      hasAudioTrack = hasAudio,
      fingerprint = fingerprint.toDto(),
      durationUs = durationUs,
    )
  }

  private fun buildEffects(choice: EffectChoice, dateLabel: String, clipDurationUs: Long): Effects {
    val videoEffects = mutableListOf<Effect>()
    videoEffects +=
      Presentation.createForWidthAndHeight(
        ClipContract.WIDTH,
        ClipContract.HEIGHT,
        Presentation.LAYOUT_SCALE_TO_FIT_WITH_CROP,
      )
    videoEffects += MotionEffects.forMotion(choice.motion, clipDurationUs)
    if (choice.fadeFromBlack) {
      videoEffects += MotionEffects.fadeFromBlack()
    }
    videoEffects += DateOverlayFactory.create(dateLabel)
    return Effects(listOf(FadeAudioProcessor(clipDurationUs = clipDurationUs)), videoEffects)
  }

  private fun exportVideo(
    transformer: androidx.media3.transformer.Transformer,
    inputPath: String,
    startMs: Long,
    output: File,
    effects: Effects,
    durationMs: Long,
  ) {
    val endMs = startMs + durationMs
    val clipping =
      MediaItem.ClippingConfiguration.Builder()
        .setStartPositionMs(startMs)
        .setEndPositionMs(endMs)
        .build()
    val mediaItem =
      MediaItem.Builder()
        .setUri(Uri.fromFile(File(inputPath)))
        .setClippingConfiguration(clipping)
        .build()
    // Media3 applies container rotation for most files. Log for device debugging.
    val rotation = OrientationFix.videoRotationDegrees(inputPath)
    Log.i(TAG, "video rotation metadata=$rotation path=${File(inputPath).name}")
    val edited =
      EditedMediaItem.Builder(mediaItem)
        .setEffects(effects)
        .build()
    val sequence = EditedMediaItemSequence.withAudioAndVideoFrom(listOf(edited))
    val composition =
      Composition.Builder(sequence)
        .setHdrMode(Composition.HDR_MODE_TONE_MAP_HDR_TO_SDR_USING_MEDIACODEC)
        .build()
    TransformerAwait.export(transformer, composition, output.absolutePath)
  }

  private fun exportPhotos(
    transformer: androidx.media3.transformer.Transformer,
    paths: List<String>,
    output: File,
    effects: Effects,
    durationMs: Long,
  ) {
    require(paths.isNotEmpty()) { "Photo normalize needs at least one image" }
    val base = durationMs / paths.size
    var assigned = 0L
    val editedImages =
      paths.mapIndexed { index, path ->
        val ms =
          if (index == paths.lastIndex) {
            durationMs - assigned
          } else {
            base
          }
        assigned += ms
        val imageItem =
          MediaItem.Builder()
            .setUri(Uri.fromFile(File(path)))
            .setImageDurationMs(ms)
            .build()
        EditedMediaItem.Builder(imageItem)
          .setFrameRate(ClipContract.FRAME_RATE)
          .setEffects(effects)
          .build()
      }

    val audioItem =
      MediaItem.Builder()
        .setUri(Uri.fromFile(silentWavFor(durationMs)))
        .build()
    val editedAudio =
      EditedMediaItem.Builder(audioItem)
        .setDurationUs(durationMs * 1_000L)
        .setRemoveVideo(true)
        .build()

    val videoSequence = EditedMediaItemSequence.withVideoFrom(editedImages)
    // Prefer explicit silent WAV so AAC config matches video-normalized clips.
    val audioSequence = EditedMediaItemSequence.withAudioFrom(listOf(editedAudio))

    val composition =
      Composition.Builder(videoSequence, audioSequence)
        .setHdrMode(Composition.HDR_MODE_TONE_MAP_HDR_TO_SDR_USING_MEDIACODEC)
        .build()
    TransformerAwait.export(transformer, composition, output.absolutePath)
  }

  companion object {
    private const val TAG = "NormalizePipeline"
  }
}
