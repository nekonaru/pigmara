import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PigmaraNative") {
      PigmaraNative.register(registrar: registrar)
    }
  }
}

/// Minimal platform bridge for iOS. Saves live in the app documents folder.
/// Sound effects are not bundled on iOS in this build, so playSound is a no-op.
class PigmaraNative {
  static func register(registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "pigmara/native",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "getSaveDir":
        let dir = FileManager.default.urls(
          for: .documentDirectory, in: .userDomainMask
        ).first
        result(dir?.path)
      case "playSound", "setMusic":
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
