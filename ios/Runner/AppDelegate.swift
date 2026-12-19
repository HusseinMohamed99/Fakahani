import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    // Native share sheet (identity card image + text), no package.
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "fakahani/share", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { [weak controller] call, result in
        guard call.method == "share" else {
          result(FlutterMethodNotImplemented)
          return
        }
        let args = call.arguments as? [String: Any] ?? [:]
        var items: [Any] = []
        if let data = args["imagePng"] as? FlutterStandardTypedData,
          let image = UIImage(data: data.data)
        {
          items.append(image)
        }
        if let text = args["text"] as? String {
          items.append(text)
        }
        guard !items.isEmpty, let controller = controller else {
          result(FlutterError(code: "share_failed", message: "Nothing to share", details: nil))
          return
        }
        let sheet = UIActivityViewController(activityItems: items, applicationActivities: nil)
        if let popover = sheet.popoverPresentationController {
          popover.sourceView = controller.view
          popover.sourceRect = CGRect(
            x: controller.view.bounds.midX, y: controller.view.bounds.midY, width: 0, height: 0)
          popover.permittedArrowDirections = []
        }
        controller.present(sheet, animated: true)
        result(nil)
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
