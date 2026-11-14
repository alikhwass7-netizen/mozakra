import Flutter
import UIKit
import WidgetKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let widgetChannelName = "com.mozakraone/widget"
  private let appGroupId = "group.com.mozakraone"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "MozakraWidgetBridge") else {
      return
    }

    let channel = FlutterMethodChannel(
      name: widgetChannelName,
      binaryMessenger: registrar.messenger()
    )

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(false)
        return
      }
      switch call.method {
      case "syncWidgetData":
        guard let args = call.arguments as? [String: Any] else {
          result(FlutterError(code: "INVALID_ARGS", message: "Expected map arguments", details: nil))
          return
        }
        let defaults = UserDefaults(suiteName: self.appGroupId) ?? UserDefaults.standard
        defaults.set(args["dueCount"] as? Int ?? 0, forKey: "mozakra_due_count")
        defaults.set(args["cardFront"] as? String ?? "", forKey: "mozakra_card_front")
        defaults.set(args["cardDeck"] as? String ?? "", forKey: "mozakra_card_deck")
        defaults.set(args["examTitle"] as? String ?? "", forKey: "mozakra_exam_title")
        defaults.set(args["examDaysLeft"] as? Int ?? -1, forKey: "mozakra_exam_days_left")
        defaults.set(args["examDateIso"] as? String ?? "", forKey: "mozakra_exam_date_iso")
        defaults.set(args["focusMinutesToday"] as? Int ?? 0, forKey: "mozakra_focus_minutes_today")
        defaults.set(args["updatedAt"] as? String ?? "", forKey: "mozakra_updated_at")
        defaults.synchronize()

        if #available(iOS 14.0, *) {
          WidgetCenter.shared.reloadAllTimelines()
        }
        result(true)

      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }
}
