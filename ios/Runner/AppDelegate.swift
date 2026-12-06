import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let renderApi = RenderHostApiImpl()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Daily reminder (flutter_local_notifications): FlutterAppDelegate forwards
    // notification callbacks to plugins, so it must be the center's delegate.
    UNUserNotificationCenter.current().delegate = self
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    // On-device render engine (AVFoundation port of the Android Media3 pipeline).
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "LifeReelRenderHostApi") {
      RenderHostApiSetup.setUp(binaryMessenger: registrar.messenger(), api: renderApi)
    }
  }
}
