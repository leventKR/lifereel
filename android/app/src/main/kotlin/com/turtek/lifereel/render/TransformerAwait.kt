package com.turtek.lifereel.render

import android.os.Handler
import android.os.Looper
import androidx.media3.common.util.UnstableApi
import androidx.media3.transformer.Composition
import androidx.media3.transformer.EditedMediaItem
import androidx.media3.transformer.ExportException
import androidx.media3.transformer.ExportResult
import androidx.media3.transformer.Transformer
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicReference

@UnstableApi
object TransformerAwait {
  private const val TIMEOUT_MINUTES = 10L

  fun export(transformer: Transformer, editedMediaItem: EditedMediaItem, path: String) {
    run(transformer) { transformer.start(editedMediaItem, path) }
  }

  fun export(transformer: Transformer, composition: Composition, path: String) {
    run(transformer) { transformer.start(composition, path) }
  }

  private fun run(transformer: Transformer, start: () -> Unit) {
    val latch = CountDownLatch(1)
    val error = AtomicReference<Exception?>(null)
    val main = Handler(Looper.getMainLooper())

    val listener =
      object : Transformer.Listener {
        override fun onCompleted(composition: Composition, exportResult: ExportResult) {
          latch.countDown()
        }

        override fun onError(
          composition: Composition,
          exportResult: ExportResult,
          exportException: ExportException,
        ) {
          error.set(exportException)
          latch.countDown()
        }
      }

    val addAndStart =
      Runnable {
        transformer.addListener(listener)
        try {
          start()
        } catch (e: Exception) {
          error.set(e)
          latch.countDown()
        }
      }

    if (Looper.myLooper() == Looper.getMainLooper()) {
      addAndStart.run()
    } else {
      main.post(addAndStart)
    }

    val finished = latch.await(TIMEOUT_MINUTES, TimeUnit.MINUTES)
    main.post { transformer.removeListener(listener) }
    if (!finished) {
      main.post { transformer.cancel() }
      throw IllegalStateException("Transformer timed out after $TIMEOUT_MINUTES minutes")
    }
    error.get()?.let { throw it }
  }
}
