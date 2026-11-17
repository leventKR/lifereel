package com.turtek.lifereel

import androidx.media3.common.util.UnstableApi
import com.turtek.lifereel.platform.RenderHostApi
import com.turtek.lifereel.platform.RenderHostApiImpl
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

@UnstableApi
class MainActivity : FlutterActivity() {
  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    RenderHostApi.setUp(
      flutterEngine.dartExecutor.binaryMessenger,
      RenderHostApiImpl(applicationContext),
    )
  }
}
