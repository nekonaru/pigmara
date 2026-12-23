import AVFoundation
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
/// Audio files are copied from the Audio folder in the bundle.
class PigmaraNative: NSObject {
  private static let allowedSounds: Set<String> = [
    "tap", "pop", "match", "win", "fail", "booster", "coin",
  ]

  private var soundPlayers: [String: AVAudioPlayer] = [:]
  private var musicPlayer: AVAudioPlayer?

  static func register(registrar: FlutterPluginRegistrar) {
    let native = PigmaraNative()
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
      case "playSound":
        let name = (call.arguments as? [String: Any])?["name"] as? String ?? ""
        native.playSound(name)
        result(nil)
      case "setMusic":
        let on = (call.arguments as? [String: Any])?["on"] as? Bool ?? false
        native.setMusic(on)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  override init() {
    super.init()
    let session = AVAudioSession.sharedInstance()
    try? session.setCategory(.ambient, mode: .default)
    try? session.setActive(true)
  }

  private func assetURL(_ relative: String) -> URL? {
    Bundle.main.resourceURL?.appendingPathComponent("Audio/\(relative)")
  }

  private func playSound(_ name: String) {
    guard Self.allowedSounds.contains(name) else { return }
    if let player = soundPlayers[name] {
      player.currentTime = 0
      player.play()
      return
    }
    guard let url = assetURL("sfx/\(name).wav"),
          let player = try? AVAudioPlayer(contentsOf: url)
    else { return }
    player.prepareToPlay()
    soundPlayers[name] = player
    player.play()
  }

  private func setMusic(_ on: Bool) {
    if musicPlayer == nil, let url = assetURL("music/cozy_loop.wav") {
      musicPlayer = try? AVAudioPlayer(contentsOf: url)
      musicPlayer?.numberOfLoops = -1
      musicPlayer?.volume = 0.5
      musicPlayer?.prepareToPlay()
    }
    if on {
      musicPlayer?.play()
    } else {
      musicPlayer?.pause()
    }
  }
}
