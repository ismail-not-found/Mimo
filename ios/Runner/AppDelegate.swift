import Flutter
import UIKit
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var widgetChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    let controller = window?.rootViewController as! FlutterViewController
    widgetChannel = FlutterMethodChannel(
      name: "com.ismail.mimo/widget",
      binaryMessenger: controller.binaryMessenger
    )
    widgetChannel?.setMethodCallHandler { [weak self] (call, result) in
      switch call.method {
      case "saveWidgetData":
        guard let args = call.arguments as? [String: Any] else {
          result(FlutterError(code: "INVALID_ARGS", message: "Expected dictionary", details: nil))
          return
        }
        let defaults = UserDefaults(suiteName: "group.com.ismail.mimo")
        defaults?.set(args["senderNickname"] as? String, forKey: "widget_sender_nickname")
        defaults?.set(args["notePreview"] as? String, forKey: "widget_note_content")
        defaults?.set(args["imageUrl"] as? String, forKey: "widget_image_url")
        defaults?.set(args["paperColor"] as? String, forKey: "widget_paper_color")
        defaults?.set(args["createdAt"] as? String, forKey: "widget_created_at")
        defaults?.synchronize()
        WidgetCenter.shared.reloadAllTimelines()
        result(nil)
      case "refreshWidget":
        WidgetCenter.shared.reloadAllTimelines()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
