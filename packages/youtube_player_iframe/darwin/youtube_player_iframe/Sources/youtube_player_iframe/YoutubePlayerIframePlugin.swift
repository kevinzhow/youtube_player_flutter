import Foundation
import WebKit

#if os(iOS)
  import Flutter
#elseif os(macOS)
  import FlutterMacOS
#else
  #error("Unsupported platform.")
#endif

public final class YoutubePlayerIframePlugin: NSObject, FlutterPlugin {
  private static let channelName = "youtube_player_iframe/timed_text_observer"
  fileprivate static let bridgeName = "youtubePlayerIframeTimedText"

  private let channel: FlutterMethodChannel
  private let registrar: FlutterPluginRegistrar
  private var observers: [String: TimedTextMessageHandler] = [:]

  private init(channel: FlutterMethodChannel, registrar: FlutterPluginRegistrar) {
    self.channel = channel
    self.registrar = registrar
    super.init()
  }

  public static func register(with registrar: FlutterPluginRegistrar) {
    #if os(iOS)
      let messenger = registrar.messenger()
    #else
      let messenger = registrar.messenger
    #endif
    let channel = FlutterMethodChannel(
      name: channelName,
      binaryMessenger: messenger
    )
    let instance = YoutubePlayerIframePlugin(channel: channel, registrar: registrar)
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "attach":
      attach(call, result: result)
    case "detach":
      guard
        let arguments = call.arguments as? [String: Any],
        let observerId = arguments["observerId"] as? String
      else {
        result(false)
        return
      }
      detach(observerId)
      result(true)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func attach(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard
      let arguments = call.arguments as? [String: Any],
      let observerId = arguments["observerId"] as? String,
      let identifier = (arguments["webViewIdentifier"] as? NSNumber)?.int64Value,
      let scriptSource = arguments["script"] as? String,
      let webView = findWebView(identifier)
    else {
      result(false)
      return
    }

    detach(observerId)

    let handler = TimedTextMessageHandler(
      observerId: observerId,
      webView: webView,
      plugin: self
    )
    let contentController = webView.configuration.userContentController
    contentController.removeScriptMessageHandler(forName: Self.bridgeName)
    contentController.add(handler, name: Self.bridgeName)
    contentController.addUserScript(
      WKUserScript(
        source: scriptSource,
        injectionTime: .atDocumentStart,
        forMainFrameOnly: false
      )
    )
    observers[observerId] = handler
    result(true)
  }

  private func findWebView(_ identifier: Int64) -> WKWebView? {
    guard
      let externalAPI = NSClassFromString("FWFWebViewFlutterWKWebViewExternalAPI")
        as? NSObject.Type
    else {
      return nil
    }

    #if os(iOS)
      let registrarSelector = NSSelectorFromString(
        "webViewForIdentifier:withPluginRegistrar:"
      )
      if externalAPI.responds(to: registrarSelector) {
        return invokeWebViewGetter(
          externalAPI,
          selector: registrarSelector,
          identifier: identifier,
          registry: registrar
        )
      }

      // webview_flutter_wkwebview < 3.26 exposes the same stable API with a
      // FlutterPluginRegistry. The registrar's backing engine is that registry.
      let engineSelector = NSSelectorFromString("flutterEngine")
      guard
        (registrar as AnyObject).responds(to: engineSelector),
        let engine = (registrar as AnyObject)
          .perform(engineSelector)?
          .takeUnretainedValue()
      else {
        return nil
      }
      return invokeWebViewGetter(
        externalAPI,
        selector: NSSelectorFromString("webViewForIdentifier:withPluginRegistry:"),
        identifier: identifier,
        registry: engine
      )
    #else
      guard let registry = registrar.viewController as? FlutterPluginRegistry else {
        return nil
      }
      return invokeWebViewGetter(
        externalAPI,
        selector: NSSelectorFromString("webViewForIdentifier:withPluginRegistry:"),
        identifier: identifier,
        registry: registry
      )
    #endif
  }

  private func invokeWebViewGetter(
    _ externalAPI: NSObject.Type,
    selector: Selector,
    identifier: Int64,
    registry: AnyObject
  ) -> WKWebView? {
    guard
      externalAPI.responds(to: selector),
      let method = class_getClassMethod(externalAPI, selector)
    else {
      return nil
    }

    typealias WebViewGetter =
      @convention(c) (
        AnyObject,
        Selector,
        Int64,
        AnyObject
      ) -> Unmanaged<AnyObject>?
    let getter = unsafeBitCast(method_getImplementation(method), to: WebViewGetter.self)
    return getter(externalAPI, selector, identifier, registry)?
      .takeUnretainedValue() as? WKWebView
  }

  private func detach(_ observerId: String) {
    guard let observer = observers.removeValue(forKey: observerId) else { return }
    observer.webView?.configuration.userContentController.removeScriptMessageHandler(
      forName: Self.bridgeName
    )
  }

  fileprivate func forward(
    observerId: String,
    webView: WKWebView,
    rawMessage: Any
  ) {
    guard
      let rawMessage = rawMessage as? String,
      let data = rawMessage.data(using: .utf8),
      let payload = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
      let timedText = payload["timedText"] as? String,
      let url = URL(string: timedText),
      Self.isAllowedTimedTextURL(url)
    else {
      return
    }

    let reportedUserAgent = (payload["userAgent"] as? String)?.nonEmpty
    let reportedCookies = (payload["cookies"] as? String)?.nonEmpty
    webView.configuration.websiteDataStore.httpCookieStore.getAllCookies {
      [weak self, weak webView] cookies in
      guard let self, let webView else { return }

      let cookieHeader =
        cookies
        .filter { Self.cookie($0, matches: url) }
        .map { "\($0.name)=\($0.value)" }
        .joined(separator: "; ")
      let userAgent: Any
      if let value = webView.customUserAgent?.nonEmpty ?? reportedUserAgent {
        userAgent = value
      } else {
        userAgent = NSNull()
      }
      let cookieValue: Any
      if !cookieHeader.isEmpty {
        cookieValue = cookieHeader
      } else if let reportedCookies {
        cookieValue = reportedCookies
      } else {
        cookieValue = NSNull()
      }

      DispatchQueue.main.async {
        self.channel.invokeMethod(
          "onTimedTextResource",
          arguments: [
            "observerId": observerId,
            "timedText": timedText,
            "userAgent": userAgent,
            "cookies": cookieValue,
          ]
        )
      }
    }
  }

  private static func isAllowedTimedTextURL(_ url: URL) -> Bool {
    guard
      url.scheme == "https",
      let host = url.host?.lowercased(),
      url.path.lowercased().contains("timedtext")
    else {
      return false
    }

    return host == "youtube.com" || host.hasSuffix(".youtube.com") || host == "youtube-nocookie.com"
      || host.hasSuffix(".youtube-nocookie.com") || host == "googlevideo.com"
      || host.hasSuffix(".googlevideo.com")
  }

  private static func cookie(_ cookie: HTTPCookie, matches url: URL) -> Bool {
    guard let host = url.host?.lowercased() else { return false }
    let domain = cookie.domain.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: "."))
    let domainMatches = host == domain || host.hasSuffix(".\(domain)")
    let pathMatches = url.path.hasPrefix(cookie.path)
    let schemeMatches = !cookie.isSecure || url.scheme == "https"
    return domainMatches && pathMatches && schemeMatches
  }
}

extension String {
  fileprivate var nonEmpty: String? { isEmpty ? nil : self }
}

private final class TimedTextMessageHandler: NSObject, WKScriptMessageHandler {
  let observerId: String
  weak var webView: WKWebView?
  private weak var plugin: YoutubePlayerIframePlugin?

  init(
    observerId: String,
    webView: WKWebView,
    plugin: YoutubePlayerIframePlugin
  ) {
    self.observerId = observerId
    self.webView = webView
    self.plugin = plugin
  }

  func userContentController(
    _ userContentController: WKUserContentController,
    didReceive message: WKScriptMessage
  ) {
    guard let webView else { return }
    plugin?.forward(
      observerId: observerId,
      webView: webView,
      rawMessage: message.body
    )
  }
}
