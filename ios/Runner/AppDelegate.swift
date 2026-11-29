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

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "CardCircleDeviceInfo") {
      let channel = FlutterMethodChannel(
        name: "cardcircle/device_info",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { call, result in
        if call.method == "getModel" {
          result(AppDelegate.modelIdentifier())
        } else if call.method == "getAppVersion" {
          // e.g. "1.0.1+1" (CFBundleShortVersionString+CFBundleVersion)
          let info = Bundle.main.infoDictionary
          let name = info?["CFBundleShortVersionString"] as? String ?? "0.0.0"
          let build = info?["CFBundleVersion"] as? String ?? "0"
          result("\(name)+\(build)")
        } else {
          result(FlutterMethodNotImplemented)
        }
      }
    }
  }

  /// Hardware identifier, e.g. "iPhone17,1". On the simulator this returns the
  /// simulated device's identifier instead of "arm64".
  private static func modelIdentifier() -> String {
    if let simulated = ProcessInfo.processInfo.environment["SIMULATOR_MODEL_IDENTIFIER"] {
      return simulated
    }
    var systemInfo = utsname()
    uname(&systemInfo)
    return withUnsafeBytes(of: &systemInfo.machine) { buffer in
      String(decoding: buffer.prefix(while: { $0 != 0 }), as: UTF8.self)
    }
  }
}
