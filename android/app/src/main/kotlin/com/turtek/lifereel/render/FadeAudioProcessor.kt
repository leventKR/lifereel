package com.turtek.lifereel.render

import androidx.media3.common.C
import androidx.media3.common.audio.AudioProcessor
import androidx.media3.common.audio.AudioProcessor.UnhandledAudioFormatException
import androidx.media3.common.audio.BaseAudioProcessor
import androidx.media3.common.util.UnstableApi
import java.nio.ByteBuffer

/**
 * Linear fade-in / fade-out on 16-bit PCM. Masks AAC frame-edge clicks at clip boundaries.
 */
@UnstableApi
class FadeAudioProcessor(
  private val clipDurationUs: Long = ClipContract.DURATION_US,
  private val fadeDurationUs: Long = ClipContract.FADE_DURATION_US,
) : BaseAudioProcessor() {
  private var sampleRate: Int = 0
  private var channelCount: Int = 0
  private var framesProcessed: Long = 0

  override fun onConfigure(inputAudioFormat: AudioProcessor.AudioFormat): AudioProcessor.AudioFormat {
    if (inputAudioFormat.encoding != C.ENCODING_PCM_16BIT) {
      throw UnhandledAudioFormatException(inputAudioFormat)
    }
    sampleRate = inputAudioFormat.sampleRate
    channelCount = inputAudioFormat.channelCount
    return inputAudioFormat
  }

  override fun queueInput(inputBuffer: ByteBuffer) {
    val remaining = inputBuffer.remaining()
    if (remaining == 0) {
      return
    }
    val output = replaceOutputBuffer(remaining)
    val bytesPerFrame = channelCount * 2
    while (inputBuffer.remaining() >= bytesPerFrame) {
      val positionUs =
        if (sampleRate == 0) 0L else framesProcessed * 1_000_000L / sampleRate
      val gain = gainAt(positionUs)
      for (ch in 0 until channelCount) {
        val sample = inputBuffer.short
        val faded =
          (sample * gain).toInt().coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
        output.putShort(faded.toShort())
      }
      framesProcessed++
    }
    output.flip()
  }

  override fun onFlush() {
    framesProcessed = 0
  }

  override fun onReset() {
    framesProcessed = 0
    sampleRate = 0
    channelCount = 0
  }

  private fun gainAt(positionUs: Long): Float {
    if (positionUs < fadeDurationUs) {
      return (positionUs.toFloat() / fadeDurationUs.toFloat()).coerceIn(0f, 1f)
    }
    val fadeOutStart = clipDurationUs - fadeDurationUs
    if (positionUs > fadeOutStart) {
      val remaining = (clipDurationUs - positionUs).toFloat()
      return (remaining / fadeDurationUs.toFloat()).coerceIn(0f, 1f)
    }
    return 1f
  }
}
