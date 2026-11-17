package com.turtek.lifereel.render

import java.io.File
import java.io.FileOutputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder

object SilentWavWriter {
  fun write(
    file: File,
    durationMs: Int = ClipContract.DURATION_MS.toInt(),
    sampleRate: Int = ClipContract.AUDIO_SAMPLE_RATE,
    channelCount: Int = ClipContract.AUDIO_CHANNEL_COUNT,
  ) {
    val numSamples = sampleRate * durationMs / 1000
    val dataSize = numSamples * channelCount * 2
    FileOutputStream(file).use { out ->
      val header = ByteBuffer.allocate(44).order(ByteOrder.LITTLE_ENDIAN)
      header.put("RIFF".toByteArray(Charsets.US_ASCII))
      header.putInt(36 + dataSize)
      header.put("WAVE".toByteArray(Charsets.US_ASCII))
      header.put("fmt ".toByteArray(Charsets.US_ASCII))
      header.putInt(16) // PCM chunk size
      header.putShort(1) // PCM format
      header.putShort(channelCount.toShort())
      header.putInt(sampleRate)
      header.putInt(sampleRate * channelCount * 2) // byte rate
      header.putShort((channelCount * 2).toShort()) // block align
      header.putShort(16) // bits per sample
      header.put("data".toByteArray(Charsets.US_ASCII))
      header.putInt(dataSize)
      out.write(header.array())
      out.write(ByteArray(dataSize))
    }
  }
}
