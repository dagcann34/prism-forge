import AVFoundation
import Flutter
import GameKit
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let storageChannelName = "com.prismforge/storage"
  private let audioChannelName = "com.prismforge/audio"
  private let gamesChannelName = "com.prismforge/games"

  // Hardened fixed-pool AVAudioEngine on a dedicated serial queue (zero UI stutter, zero ObjC crash).
  private let audioQueue = DispatchQueue(label: "com.prismforge.audio", qos: .userInteractive)
  private let audioEngine = AVAudioEngine()
  private let audioPoolSize = 6
  private var audioPool: [AVAudioPlayerNode] = []
  private var audioPoolIndex = 0
  private var audioPoolFormat: AVAudioFormat?
  private var isAudioConfigured = false
  private var isAudioInterrupted = false
  private var observersRegistered = false

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    registerAudioObservers()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func registerAudioObservers() {
    guard !observersRegistered else { return }
    observersRegistered = true
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleAudioInterruption(_:)),
      name: AVAudioSession.interruptionNotification,
      object: nil
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(handleAudioConfigChange(_:)),
      name: .AVAudioEngineConfigurationChange,
      object: nil
    )
  }

  @objc private func handleAudioInterruption(_ notification: Notification) {
    guard let info = notification.userInfo,
          let typeRaw = info[AVAudioSessionInterruptionTypeKey] as? UInt,
          let type = AVAudioSession.InterruptionType(rawValue: typeRaw) else {
      return
    }
    audioQueue.async { [weak self] in
      guard let self = self else { return }
      if type == .began {
        self.isAudioInterrupted = true
        if self.audioEngine.isRunning {
          self.audioEngine.pause()
        }
      } else if type == .ended {
        self.isAudioInterrupted = false
      }
    }
  }

  @objc private func handleAudioConfigChange(_ notification: Notification) {
    audioQueue.async { [weak self] in
      guard let self = self else { return }
      if self.audioEngine.isRunning {
        self.audioEngine.stop()
      }
      self.isAudioConfigured = false
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let messenger = engineBridge.applicationRegistrar.messenger()

    // 1. Offline local progress storage (UserDefaults).
    let storageChannel = FlutterMethodChannel(
      name: storageChannelName,
      binaryMessenger: messenger
    )
    storageChannel.setMethodCallHandler { call, result in
      let defaults = UserDefaults.standard
      guard let args = call.arguments as? [String: String], let key = args["key"] else {
        result(FlutterError(code: "INVALID_ARGS", message: "Missing key", details: nil))
        return
      }
      switch call.method {
      case "read":
        result(defaults.string(forKey: key))
      case "write":
        guard let value = args["value"] else {
          result(FlutterError(code: "INVALID_ARGS", message: "Missing value", details: nil))
          return
        }
        defaults.set(value, forKey: key)
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    // 2. Offline procedural PCM playback (Fixed-pool AVAudioEngine, respects mute switch).
    let audioChannel = FlutterMethodChannel(
      name: audioChannelName,
      binaryMessenger: messenger
    )
    audioChannel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      if call.method == "playPcm",
         let args = call.arguments as? [String: Any],
         let typedData = args["pcm"] as? FlutterStandardTypedData {
        let sampleRate = (args["sampleRate"] as? Int) ?? 22050
        self.playPcm(data: typedData.data, sampleRate: Double(sampleRate))
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    // 3. Real Native Apple Game Center Identity, Leaderboards & Achievements (GameKit).
    let gamesChannel = FlutterMethodChannel(
      name: gamesChannelName,
      binaryMessenger: messenger
    )
    gamesChannel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(["connected": false])
        return
      }
      switch call.method {
      case "getProfile":
        result(self.currentGameCenterProfile())
      case "signIn":
        self.signInGameCenter(result: result)
      case "submitScore":
        if let args = call.arguments as? [String: Any],
           let leaderboardId = args["leaderboardId"] as? String,
           let score = args["score"] as? Int {
          self.submitGameCenterScore(leaderboardId: leaderboardId, score: score)
        }
        result(nil)
      case "unlockAchievement":
        if let args = call.arguments as? [String: Any],
           let achievementId = args["achievementId"] as? String {
          self.unlockGameCenterAchievement(achievementId: achievementId)
        }
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // MARK: - Apple Game Center (GameKit)

  private func currentGameCenterProfile() -> [String: Any] {
    let player = GKLocalPlayer.local
    guard player.isAuthenticated else {
      return ["connected": false, "provider": "apple_game_center"]
    }
    let pid = !player.teamPlayerID.isEmpty ? player.teamPlayerID : player.gamePlayerID
    let name = !player.displayName.isEmpty ? player.displayName : player.alias
    return [
      "connected": true,
      "playerId": pid,
      "displayName": name,
      "provider": "apple_game_center",
    ]
  }

  private func topMostViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }
    let root = scenes.first?.windows.first(where: { $0.isKeyWindow })?.rootViewController
      ?? scenes.first?.windows.first?.rootViewController
    var current = root
    while let presented = current?.presentedViewController {
      current = presented
    }
    return current
  }

  private func signInGameCenter(result: @escaping FlutterResult) {
    DispatchQueue.main.async { [weak self] in
      guard let self = self else {
        result(["connected": false, "provider": "apple_game_center"])
        return
      }
      let localPlayer = GKLocalPlayer.local
      if localPlayer.isAuthenticated {
        result(self.currentGameCenterProfile())
        return
      }

      var resolved = false
      let finishOnce: ([String: Any]) -> Void = { payload in
        guard !resolved else { return }
        resolved = true
        result(payload)
      }

      localPlayer.authenticateHandler = { [weak self] viewController, error in
        DispatchQueue.main.async {
          guard let self = self else {
            finishOnce(["connected": false, "provider": "apple_game_center"])
            return
          }
          if let vc = viewController {
            if let presenter = self.topMostViewController() {
              presenter.present(vc, animated: true, completion: nil)
            } else {
              finishOnce(["connected": false, "provider": "apple_game_center"])
            }
            return
          }
          if error != nil {
            finishOnce(["connected": false, "provider": "apple_game_center"])
            return
          }
          finishOnce(self.currentGameCenterProfile())
        }
      }
    }
  }

  private func submitGameCenterScore(leaderboardId: String, score: Int) {
    guard GKLocalPlayer.local.isAuthenticated, score > 0 else { return }
    if #available(iOS 14.0, *) {
      GKLeaderboard.submitScore(
        score,
        context: 0,
        player: GKLocalPlayer.local,
        leaderboardIDs: [leaderboardId]
      ) { _ in }
    }
  }

  private func unlockGameCenterAchievement(achievementId: String) {
    guard GKLocalPlayer.local.isAuthenticated else { return }
    let achievement = GKAchievement(identifier: achievementId)
    achievement.percentComplete = 100.0
    achievement.showsCompletionBanner = true
    GKAchievement.report([achievement]) { _ in }
  }

  // MARK: - Crash-Proof Fixed-Pool AVAudioEngine

  private func ensureAudioPoolReady(sampleRate: Double) -> AVAudioFormat? {
    if isAudioConfigured,
       let fmt = audioPoolFormat,
       abs(fmt.sampleRate - sampleRate) < 1.0,
       audioEngine.isRunning {
      return fmt
    }
    do {
      try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
      try AVAudioSession.sharedInstance().setActive(true)

      guard let format = AVAudioFormat(
        commonFormat: .pcmFormatFloat32,
        sampleRate: sampleRate,
        channels: 1,
        interleaved: false
      ) else {
        return nil
      }

      if audioEngine.isRunning {
        audioEngine.stop()
      }
      if !audioPool.isEmpty {
        for node in audioPool {
          node.stop()
          if node.engine != nil {
            audioEngine.detach(node)
          }
        }
        audioPool.removeAll()
      }

      for _ in 0..<audioPoolSize {
        let node = AVAudioPlayerNode()
        audioEngine.attach(node)
        audioEngine.connect(node, to: audioEngine.mainMixerNode, format: format)
        audioPool.append(node)
      }

      audioEngine.prepare()
      try audioEngine.start()
      audioPoolFormat = format
      isAudioConfigured = true
      return format
    } catch {
      isAudioConfigured = false
      return nil
    }
  }

  private func playPcm(data: Data, sampleRate: Double) {
    let frameCount = data.count / MemoryLayout<Int16>.size
    guard frameCount > 0 else { return }

    audioQueue.async { [weak self] in
      guard let self = self, !self.isAudioInterrupted else { return }
      guard let format = self.ensureAudioPoolReady(sampleRate: sampleRate),
            !self.audioPool.isEmpty,
            let buffer = AVAudioPCMBuffer(
              pcmFormat: format,
              frameCapacity: AVAudioFrameCount(frameCount)
            ),
            let channelData = buffer.floatChannelData?[0] else {
        return
      }

      buffer.frameLength = AVAudioFrameCount(frameCount)
      data.withUnsafeBytes { rawBuf in
        let int16Ptr = rawBuf.bindMemory(to: Int16.self)
        for i in 0..<frameCount {
          channelData[i] = Float(int16Ptr[i]) / 32768.0
        }
      }

      let player = self.audioPool[self.audioPoolIndex % self.audioPool.count]
      self.audioPoolIndex = (self.audioPoolIndex + 1) % self.audioPool.count
      guard self.audioEngine.isRunning, player.engine != nil else { return }

      if player.isPlaying {
        player.stop()
      }
      player.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
      player.play()
    }
  }
}
