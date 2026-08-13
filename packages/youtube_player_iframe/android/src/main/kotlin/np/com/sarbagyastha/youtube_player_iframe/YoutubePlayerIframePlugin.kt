package np.com.sarbagyastha.youtube_player_iframe

import android.net.Uri
import android.webkit.CookieManager
import android.webkit.WebView
import androidx.webkit.ScriptHandler
import androidx.webkit.WebViewCompat
import androidx.webkit.WebViewFeature
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject

/** Adds timed-text resource observation to the WebView used by the player. */
class YoutubePlayerIframePlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private lateinit var binding: FlutterPlugin.FlutterPluginBinding
    private lateinit var channel: MethodChannel
    private val observers = mutableMapOf<String, Observer>()

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        this.binding = binding
        channel = MethodChannel(binding.binaryMessenger, CHANNEL_NAME)
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "attach" -> attach(call, result)
            "detach" -> {
                val observerId = call.argument<String>("observerId")
                if (observerId != null) detach(observerId)
                result.success(true)
            }
            else -> result.notImplemented()
        }
    }

    private fun attach(call: MethodCall, result: MethodChannel.Result) {
        val observerId = call.argument<String>("observerId")
        val identifier = call.argument<Number>("webViewIdentifier")?.toLong()
        val script = call.argument<String>("script")
        if (observerId == null || identifier == null || script == null) {
            result.error("invalid_arguments", "Missing observer attachment arguments.", null)
            return
        }

        if (!WebViewFeature.isFeatureSupported(WebViewFeature.WEB_MESSAGE_LISTENER) ||
            !WebViewFeature.isFeatureSupported(WebViewFeature.DOCUMENT_START_SCRIPT)
        ) {
            result.success(false)
            return
        }

        val webView = findWebView(identifier)
        if (webView == null) {
            result.success(false)
            return
        }

        detach(observerId)
        WebViewCompat.addWebMessageListener(webView, BRIDGE_NAME, setOf("*")) {
                view,
                message,
                _,
                _,
                _ ->
            val data = message.data ?: return@addWebMessageListener
            forwardTimedText(observerId, view, data)
        }
        val scriptHandler = WebViewCompat.addDocumentStartJavaScript(
            webView,
            script,
            setOf("*"),
        )
        observers[observerId] = Observer(webView, scriptHandler)
        result.success(true)
    }

    private fun forwardTimedText(observerId: String, webView: WebView, rawMessage: String) {
        val payload = try {
            JSONObject(rawMessage)
        } catch (_: Exception) {
            return
        }

        val timedText = payload.optString("timedText")
        if (!isAllowedTimedTextUrl(timedText)) return

        val userAgent = webView.settings.userAgentString
            ?: payload.optionalString("userAgent")
        val cookies = CookieManager.getInstance().getCookie(timedText)
            ?: payload.optionalString("cookies")

        webView.post {
            channel.invokeMethod(
                "onTimedTextResource",
                mapOf(
                    "observerId" to observerId,
                    "timedText" to timedText,
                    "userAgent" to userAgent,
                    "cookies" to cookies,
                ),
            )
        }
    }

    private fun detach(observerId: String) {
        val observer = observers.remove(observerId) ?: return
        observer.scriptHandler.remove()
        WebViewCompat.removeWebMessageListener(observer.webView, BRIDGE_NAME)
    }

    private fun findWebView(identifier: Long): WebView? {
        val externalApi = try {
            Class.forName("io.flutter.plugins.webviewflutter.WebViewFlutterAndroidExternalApi")
        } catch (_: ReflectiveOperationException) {
            return null
        }

        return try {
            val method = externalApi.getMethod(
                "getWebView",
                FlutterPlugin.FlutterPluginBinding::class.java,
                java.lang.Long.TYPE,
            )
            method.invoke(null, binding, identifier) as? WebView
        } catch (_: NoSuchMethodException) {
            // webview_flutter_android < 4.13 exposes the same stable API with
            // FlutterEngine instead of FlutterPluginBinding.
            try {
                val method = externalApi.getMethod(
                    "getWebView",
                    FlutterEngine::class.java,
                    java.lang.Long.TYPE,
                )
                method.invoke(null, binding.flutterEngine, identifier) as? WebView
            } catch (_: ReflectiveOperationException) {
                null
            }
        } catch (_: ReflectiveOperationException) {
            null
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        observers.keys.toList().forEach(::detach)
        channel.setMethodCallHandler(null)
    }

    private data class Observer(
        val webView: WebView,
        val scriptHandler: ScriptHandler,
    )

    private companion object {
        const val CHANNEL_NAME = "youtube_player_iframe/timed_text_observer"
        const val BRIDGE_NAME = "youtubePlayerIframeTimedText"

        fun JSONObject.optionalString(key: String): String? {
            if (!has(key) || isNull(key)) return null
            return optString(key).takeIf(String::isNotEmpty)
        }

        fun isAllowedTimedTextUrl(value: String): Boolean {
            val uri = try {
                Uri.parse(value)
            } catch (_: Exception) {
                return false
            }
            val host = uri.host?.lowercase() ?: return false
            val isAllowedHost = host == "youtube.com" ||
                host.endsWith(".youtube.com") ||
                host == "youtube-nocookie.com" ||
                host.endsWith(".youtube-nocookie.com") ||
                host == "googlevideo.com" ||
                host.endsWith(".googlevideo.com")
            return uri.scheme == "https" &&
                isAllowedHost &&
                uri.path?.lowercase()?.contains("timedtext") == true
        }
    }
}
