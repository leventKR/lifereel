package com.turtek.lifereel.render

import kotlin.random.Random

enum class MotionEffect(val id: Int) {
  ZOOM_IN(0),
  ZOOM_OUT(1),
  PAN_LEFT(2),
  PAN_RIGHT(3),
  TILT_ZOOM(4),
}

data class EffectChoice(
  val motion: MotionEffect,
  val fadeFromBlack: Boolean,
)

object EffectSelector {
  fun select(dayId: String, previousEffectId: Int?): EffectChoice {
    val seed = dayId.hashCode().toLong()
    val all = MotionEffect.entries
    var idx = Random(seed).nextInt(all.size)
    if (previousEffectId != null && all[idx].id == previousEffectId) {
      idx = (idx + 1) % all.size
    }
    val fadeFromBlack = Random(seed xor 0xA5A5A5A5L).nextInt(5) == 0
    return EffectChoice(all[idx], fadeFromBlack)
  }
}
