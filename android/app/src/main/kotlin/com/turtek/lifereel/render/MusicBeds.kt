package com.turtek.lifereel.render

import android.content.Context
import java.io.File
import java.io.FileOutputStream
import java.io.IOException

/**
 * Three soundtrack beds packaged as MP3 assets:
 * memories, golden_hour, uplift.
 * Ids passed from Flutter: bed:memories, bed:golden_hour, bed:uplift.
 * Anything else is treated as an absolute file path.
 */
object MusicBeds {
  private val KNOWN_BEDS = setOf("memories", "golden_hour", "uplift")

  fun resolve(context: Context, key: String): File {
    if (!key.startsWith("bed:")) {
      val file = File(key)
      require(file.exists()) { "Müzik dosyası yok: $key" }
      return file
    }
    val id = key.removePrefix("bed:")
    require(id in KNOWN_BEDS) { "Bilinmeyen parça: $id" }

    val dir = File(context.cacheDir, "lifereel_music").also { it.mkdirs() }
    val out = File(dir, "$id.mp3")
    if (!out.exists() || out.length() == 0L) {
      val assetPaths = listOf(
        "flutter_assets/assets/audio/$id.mp3",
        "assets/audio/$id.mp3"
      )
      var copied = false
      for (path in assetPaths) {
        try {
          context.assets.open(path).use { input ->
            FileOutputStream(out).use { output ->
              input.copyTo(output)
            }
          }
          copied = true
          break
        } catch (_: IOException) {
          // try next candidate
        }
      }
      require(copied && out.exists() && out.length() > 0) {
        "Müzik varlığı kopyalanamadı: $id"
      }
    }
    return out
  }
}
