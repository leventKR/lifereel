package com.turtek.lifereel.render

import android.opengl.Matrix as GlMatrix
import androidx.media3.common.util.UnstableApi
import androidx.media3.effect.GlMatrixTransformation
import androidx.media3.effect.RgbMatrix

@UnstableApi
object MotionEffects {
  /** Motion spans the whole clip, so longer clips move more slowly. */
  fun forMotion(
    effect: MotionEffect,
    clipDurationUs: Long = ClipContract.DURATION_US,
  ): GlMatrixTransformation =
    when (effect) {
      MotionEffect.ZOOM_IN -> timedScale(1.00f, 1.08f, clipDurationUs)
      MotionEffect.ZOOM_OUT -> timedScale(1.08f, 1.00f, clipDurationUs)
      MotionEffect.PAN_LEFT -> timedPan(0.06f, -0.06f, clipDurationUs)
      MotionEffect.PAN_RIGHT -> timedPan(-0.06f, 0.06f, clipDurationUs)
      MotionEffect.TILT_ZOOM -> timedTiltZoom(clipDurationUs)
    }

  fun fadeFromBlack(): RgbMatrix =
    RgbMatrix { presentationTimeUs, _ ->
      val frame = presentationTimeUs / 33_333L
      val brightness =
        when {
          frame <= 0L -> 0f
          frame >= 3L -> 1f
          else -> frame / 3f
        }
      floatArrayOf(
        brightness, 0f, 0f, 0f,
        0f, brightness, 0f, 0f,
        0f, 0f, brightness, 0f,
        0f, 0f, 0f, 1f,
      )
    }

  private fun progress(presentationTimeUs: Long, clipDurationUs: Long): Float =
    (presentationTimeUs.toFloat() / clipDurationUs.coerceAtLeast(1L).toFloat()).coerceIn(0f, 1f)

  private fun timedScale(from: Float, to: Float, clipDurationUs: Long): GlMatrixTransformation =
    GlMatrixTransformation { presentationTimeUs ->
      val t = progress(presentationTimeUs, clipDurationUs)
      val scale = from + (to - from) * t
      identityScaled(scale)
    }

  private fun timedPan(fromX: Float, toX: Float, clipDurationUs: Long): GlMatrixTransformation =
    GlMatrixTransformation { presentationTimeUs ->
      val t = progress(presentationTimeUs, clipDurationUs)
      val x = fromX + (toX - fromX) * t
      // Slight zoom so pan edges stay covered.
      val m = identityScaled(1.08f)
      GlMatrix.translateM(m, 0, x, 0f, 0f)
      m
    }

  private fun timedTiltZoom(clipDurationUs: Long): GlMatrixTransformation =
    GlMatrixTransformation { presentationTimeUs ->
      val t = progress(presentationTimeUs, clipDurationUs)
      val degrees = -2f + 4f * t
      val scale = 1.10f
      val m = FloatArray(16)
      GlMatrix.setIdentityM(m, 0)
      GlMatrix.scaleM(m, 0, scale, scale, 1f)
      GlMatrix.rotateM(m, 0, degrees, 0f, 0f, 1f)
      m
    }

  private fun identityScaled(scale: Float): FloatArray {
    val m = FloatArray(16)
    GlMatrix.setIdentityM(m, 0)
    GlMatrix.scaleM(m, 0, scale, scale, 1f)
    return m
  }
}
