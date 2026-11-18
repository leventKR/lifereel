package com.turtek.lifereel.render

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.ServiceInfo
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.media3.common.util.UnstableApi
import androidx.work.CoroutineWorker
import androidx.work.ForegroundInfo
import androidx.work.WorkerParameters
import androidx.work.workDataOf
import com.turtek.lifereel.platform.RemuxRequest
import java.io.File

@UnstableApi
class MonthRenderWorker(
  context: Context,
  params: WorkerParameters,
) : CoroutineWorker(context, params) {
  override suspend fun getForegroundInfo(): ForegroundInfo = foreground("Preparing your film")

  override suspend fun doWork(): Result {
    val title = inputData.getString(KEY_TITLE) ?: "Monthly film"
    val output = inputData.getString(KEY_OUTPUT) ?: return Result.failure()
    val clips = inputData.getStringArray(KEY_CLIPS)?.toList().orEmpty()
    val musicKey = inputData.getString(KEY_MUSIC)?.takeIf { it.isNotBlank() }
    val musicStartMs = inputData.getLong(KEY_MUSIC_START_MS, 0L).coerceAtLeast(0L)
    val variable = inputData.getBoolean(KEY_VARIABLE, false)
    val slotsMs = inputData.getLongArray(KEY_SLOTS_MS)?.takeIf { it.size == clips.size }
    // Fail-closed: missing key means watermark on.
    val watermark = inputData.getBoolean(KEY_WATERMARK, true)
    if (clips.isEmpty()) {
      return Result.failure(workDataOf(KEY_MESSAGE to "No clips to put together"))
    }

    try {
      setForeground(foreground("Putting $title together"))
    } catch (e: Exception) {
      Log.w(TAG, "Foreground notification skipped", e)
    }

    return try {
      val remux =
        MonthRemuxer(applicationContext).remux(
          RemuxRequest(
            clipPaths = clips,
            outputPath = output,
            forceFallback = false,
          ),
          variableDuration = variable,
          slotsUs = slotsMs?.map { ClipContract.snapDurationMs(it) * 1_000L },
        )
      val musicOut = File(musicOutputFor(output))
      var playback: String
      val elapsed: Long
      var durationUs: Long
      var message: String
      if (musicKey == null) {
        if (musicOut.exists()) musicOut.delete()
        playback = remux.outputPath
        elapsed = remux.elapsedMs
        durationUs = remux.outputDurationUs
        message = "Ready"
      } else {
        try {
          setForeground(foreground("Adding music to $title"))
        } catch (e: Exception) {
          Log.w(TAG, "Foreground notification skipped", e)
        }
        val musicFile = MusicBeds.resolve(applicationContext, musicKey)
        val mix =
          MusicMixer().mix(
            filmPath = remux.outputPath,
            musicPath = musicFile.absolutePath,
            outputPath = musicOut.absolutePath,
            musicStartMs = musicStartMs,
          )
        playback = mix.outputPath
        elapsed = remux.elapsedMs + mix.elapsedMs
        durationUs = mix.outputDurationUs
        message = "Ready with music"
      }
      if (watermark) {
        try {
          setForeground(foreground("Finishing $title"))
        } catch (e: Exception) {
          Log.w(TAG, "Foreground notification skipped", e)
        }
        val marked = File(watermarkOutputFor(playback))
        WatermarkBurner.apply(applicationContext, File(playback), marked)
        // Keep dry remux clean for year composition; only playback is marked.
        if (playback != remux.outputPath && File(playback).exists()) {
          File(playback).delete()
        }
        playback = marked.absolutePath
        durationUs = CodecFingerprint.durationUs(marked)
        message = if (musicKey == null) "Ready" else "Ready with music"
      } else {
        val stale = File(watermarkOutputFor(playback))
        if (stale.exists()) stale.delete()
      }
      val doneText =
        when {
          watermark && musicKey != null -> "$title is ready, with music"
          watermark -> "$title is ready"
          musicKey != null -> "$title is ready, with music"
          else -> "$title is ready"
        }
      notifyDone(doneText)
      Result.success(
        workDataOf(
          KEY_OUTPUT to remux.outputPath,
          KEY_PLAYBACK to playback,
          KEY_ELAPSED to elapsed,
          KEY_FALLBACK to remux.usedFallback,
          KEY_DURATION to durationUs,
          KEY_MESSAGE to message,
        ),
      )
    } catch (e: Exception) {
      Log.e(TAG, "Month render failed", e)
      notifyDone("Couldn't create $title")
      Result.failure(workDataOf(KEY_MESSAGE to (e.message ?: "Couldn't create the film")))
    }
  }

  private fun foreground(text: String): ForegroundInfo {
    ensureChannel()
    val notification =
      NotificationCompat.Builder(applicationContext, CHANNEL_ID)
        .setSmallIcon(android.R.drawable.stat_sys_download)
        .setContentTitle("LifeReel")
        .setContentText(text)
        .setOngoing(true)
        .setOnlyAlertOnce(true)
        .build()
    return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
      ForegroundInfo(
        NOTIF_RUNNING,
        notification,
        ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
      )
    } else {
      ForegroundInfo(NOTIF_RUNNING, notification)
    }
  }

  private fun notifyDone(text: String) {
    ensureChannel()
    val manager =
      applicationContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    val notification: Notification =
      NotificationCompat.Builder(applicationContext, CHANNEL_ID)
        .setSmallIcon(android.R.drawable.stat_sys_download_done)
        .setContentTitle("LifeReel")
        .setContentText(text)
        .setAutoCancel(true)
        .build()
    manager.notify(NOTIF_DONE, notification)
  }

  private fun ensureChannel() {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
    val manager =
      applicationContext.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
    val channel =
      NotificationChannel(
        CHANNEL_ID,
        "Monthly film",
        NotificationManager.IMPORTANCE_LOW,
      )
    manager.createNotificationChannel(channel)
  }

  companion object {
    private const val TAG = "MonthRenderWorker"
    const val CHANNEL_ID = "lifereel_month"
    const val KEY_TITLE = "title"
    const val KEY_OUTPUT = "output"
    const val KEY_PLAYBACK = "playback"
    const val KEY_CLIPS = "clips"
    const val KEY_MUSIC = "music"
    const val KEY_MUSIC_START_MS = "musicStartMs"
    const val KEY_VARIABLE = "variable"
    const val KEY_SLOTS_MS = "slotsMs"
    const val KEY_WATERMARK = "watermark"
    const val KEY_ELAPSED = "elapsedMs"
    const val KEY_FALLBACK = "usedFallback"
    const val KEY_DURATION = "durationUs"
    const val KEY_MESSAGE = "message"
    private const val NOTIF_RUNNING = 4101
    private const val NOTIF_DONE = 4102

    fun workName(channelId: Long, yearMonth: String) = "month-$channelId-$yearMonth"

    fun spanName(channelId: Long, spanId: String) = "span-$channelId-$spanId"

    fun musicOutputFor(dryPath: String): String {
      val file = File(dryPath)
      return File(file.parentFile, "${file.nameWithoutExtension}_music.mp4").absolutePath
    }

    fun watermarkOutputFor(path: String): String {
      val file = File(path)
      val base = file.nameWithoutExtension.removeSuffix("_music")
      return File(file.parentFile, "${base}_wm.mp4").absolutePath
    }
  }
}
