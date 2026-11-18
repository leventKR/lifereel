package com.turtek.lifereel.platform

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.util.Log
import androidx.media3.common.util.UnstableApi
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkInfo
import androidx.work.WorkManager
import androidx.work.workDataOf
import com.turtek.lifereel.render.MonthRemuxer
import com.turtek.lifereel.render.MonthRenderWorker
import com.turtek.lifereel.render.NormalizePipeline
import com.turtek.lifereel.render.PocInputFactory
import com.turtek.lifereel.render.SilentWavWriter
import com.turtek.lifereel.render.ThumbnailExtractor
import java.io.File
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

@UnstableApi
class RenderHostApiImpl(
  private val context: Context,
) : RenderHostApi {
  private val executor = Executors.newSingleThreadExecutor { r ->
    Thread(r, "lifereel-render").apply { isDaemon = true }
  }
  private val mainHandler = Handler(Looper.getMainLooper())

  private val workRoot: File
    get() = File(context.cacheDir, "lifereel_poc").also { it.mkdirs() }

  private fun silentWav(durationMs: Long): File =
    File(workRoot, "silent_${durationMs}ms.wav").also { file ->
      if (!file.exists()) {
        SilentWavWriter.write(file, durationMs = durationMs.toInt())
      }
    }

  private val normalizePipeline by lazy { NormalizePipeline(context, ::silentWav) }
  private val remuxer by lazy { MonthRemuxer(context) }
  private val pocFactory by lazy { PocInputFactory(context) }

  override fun ping(): String = "pong"

  override fun preparePocInputs(callback: (Result<PreparePocInputsResult>) -> Unit) {
    executor.execute {
      try {
        val result = pocFactory.prepare()
        mainHandler.post { callback(Result.success(result)) }
      } catch (t: Throwable) {
        Log.e(TAG, "preparePocInputs failed", t)
        mainHandler.post { callback(Result.failure(t)) }
      }
    }
  }

  override fun normalize(
    request: NormalizeRequest,
    callback: (Result<NormalizeResult>) -> Unit,
  ) {
    executor.execute {
      try {
        val result = normalizePipeline.normalize(request)
        mainHandler.post { callback(Result.success(result)) }
      } catch (t: Throwable) {
        Log.e(TAG, "normalize failed", t)
        mainHandler.post { callback(Result.failure(t)) }
      }
    }
  }

  override fun remuxMonth(
    request: RemuxRequest,
    callback: (Result<RemuxResult>) -> Unit,
  ) {
    executor.execute {
      try {
        val result = remuxer.remux(request)
        mainHandler.post { callback(Result.success(result)) }
      } catch (t: Throwable) {
        Log.e(TAG, "remuxMonth failed", t)
        mainHandler.post { callback(Result.failure(t)) }
      }
    }
  }

  override fun enqueueMonthRender(
    request: MonthRenderRequest,
    callback: (Result<MonthRenderStatus>) -> Unit,
  ) {
    executor.execute {
      try {
        val data =
          workDataOf(
            MonthRenderWorker.KEY_TITLE to request.title,
            MonthRenderWorker.KEY_OUTPUT to request.outputPath,
            MonthRenderWorker.KEY_CLIPS to request.clipPaths.toTypedArray(),
            MonthRenderWorker.KEY_MUSIC to (request.musicPath ?: ""),
            MonthRenderWorker.KEY_MUSIC_START_MS to request.musicStartMs.coerceAtLeast(0L),
            MonthRenderWorker.KEY_WATERMARK to request.watermark,
            MonthRenderWorker.KEY_SLOTS_MS to
              request.clipDurationsMs
                ?.takeIf { it.size == request.clipPaths.size }
                ?.toLongArray(),
          )
        val work =
          OneTimeWorkRequestBuilder<MonthRenderWorker>()
            .setInputData(data)
            .build()
        WorkManager.getInstance(context).enqueueUniqueWork(
          MonthRenderWorker.workName(request.channelId, request.yearMonth),
          ExistingWorkPolicy.REPLACE,
          work,
        )
        val status = statusOf(MonthRenderWorker.workName(request.channelId, request.yearMonth))
        mainHandler.post { callback(Result.success(status)) }
      } catch (t: Throwable) {
        Log.e(TAG, "enqueueMonthRender failed", t)
        mainHandler.post { callback(Result.failure(t)) }
      }
    }
  }

  override fun getMonthRenderStatus(
    channelId: Long,
    yearMonth: String,
    callback: (Result<MonthRenderStatus>) -> Unit,
  ) {
    executor.execute {
      try {
        val status = statusOf(MonthRenderWorker.workName(channelId, yearMonth))
        mainHandler.post { callback(Result.success(status)) }
      } catch (t: Throwable) {
        Log.e(TAG, "getMonthRenderStatus failed", t)
        mainHandler.post { callback(Result.failure(t)) }
      }
    }
  }

  override fun enqueueSpanRender(
    request: SpanRenderRequest,
    callback: (Result<MonthRenderStatus>) -> Unit,
  ) {
    executor.execute {
      try {
        val data =
          workDataOf(
            MonthRenderWorker.KEY_TITLE to request.title,
            MonthRenderWorker.KEY_OUTPUT to request.outputPath,
            MonthRenderWorker.KEY_CLIPS to request.clipPaths.toTypedArray(),
            MonthRenderWorker.KEY_MUSIC to (request.musicPath ?: ""),
            MonthRenderWorker.KEY_MUSIC_START_MS to request.musicStartMs.coerceAtLeast(0L),
            MonthRenderWorker.KEY_VARIABLE to request.variableDuration,
            MonthRenderWorker.KEY_WATERMARK to request.watermark,
          )
        val work =
          OneTimeWorkRequestBuilder<MonthRenderWorker>()
            .setInputData(data)
            .build()
        val name = MonthRenderWorker.spanName(request.channelId, request.spanId)
        WorkManager.getInstance(context).enqueueUniqueWork(
          name,
          ExistingWorkPolicy.REPLACE,
          work,
        )
        val status = statusOf(name)
        mainHandler.post { callback(Result.success(status)) }
      } catch (t: Throwable) {
        Log.e(TAG, "enqueueSpanRender failed", t)
        mainHandler.post { callback(Result.failure(t)) }
      }
    }
  }

  override fun getSpanRenderStatus(
    channelId: Long,
    spanId: String,
    callback: (Result<MonthRenderStatus>) -> Unit,
  ) {
    executor.execute {
      try {
        val status = statusOf(MonthRenderWorker.spanName(channelId, spanId))
        mainHandler.post { callback(Result.success(status)) }
      } catch (t: Throwable) {
        Log.e(TAG, "getSpanRenderStatus failed", t)
        mainHandler.post { callback(Result.failure(t)) }
      }
    }
  }

  private fun statusOf(workName: String): MonthRenderStatus {
    val infos =
      WorkManager.getInstance(context)
        .getWorkInfosForUniqueWork(workName)
        .get(3, TimeUnit.SECONDS)
    val info = infos.firstOrNull() ?: return idleStatus()
    val data = info.outputData
    return when (info.state) {
      WorkInfo.State.ENQUEUED,
      WorkInfo.State.RUNNING,
      WorkInfo.State.BLOCKED,
      ->
        MonthRenderStatus(
          state = "running",
          outputPath = "",
          elapsedMs = 0,
          usedFallback = false,
          outputDurationUs = 0,
          message = "Putting your film together",
          playbackPath = "",
        )
      WorkInfo.State.SUCCEEDED -> {
        val dry = data.getString(MonthRenderWorker.KEY_OUTPUT) ?: ""
        val playback = data.getString(MonthRenderWorker.KEY_PLAYBACK) ?: dry
        MonthRenderStatus(
          state = "succeeded",
          outputPath = dry,
          elapsedMs = data.getLong(MonthRenderWorker.KEY_ELAPSED, 0),
          usedFallback = data.getBoolean(MonthRenderWorker.KEY_FALLBACK, false),
          outputDurationUs = data.getLong(MonthRenderWorker.KEY_DURATION, 0),
          message = data.getString(MonthRenderWorker.KEY_MESSAGE) ?: "Ready",
          playbackPath = playback,
        )
      }
      WorkInfo.State.FAILED,
      WorkInfo.State.CANCELLED,
      ->
        MonthRenderStatus(
          state = "failed",
          outputPath = "",
          elapsedMs = 0,
          usedFallback = false,
          outputDurationUs = 0,
          message = data.getString(MonthRenderWorker.KEY_MESSAGE) ?: "Couldn't create the film",
          playbackPath = "",
        )
      else -> idleStatus()
    }
  }

  private fun idleStatus() =
    MonthRenderStatus(
      state = "idle",
      outputPath = "",
      elapsedMs = 0,
      usedFallback = false,
      outputDurationUs = 0,
      message = "",
      playbackPath = "",
    )

  override fun extractThumbnail(
    request: ThumbnailRequest,
    callback: (Result<ThumbnailResult>) -> Unit,
  ) {
    executor.execute {
      try {
        val result = ThumbnailExtractor.extract(request)
        mainHandler.post { callback(Result.success(result)) }
      } catch (t: Throwable) {
        Log.e(TAG, "extractThumbnail failed", t)
        mainHandler.post { callback(Result.failure(t)) }
      }
    }
  }

  companion object {
    private const val TAG = "RenderHostApi"
  }
}
