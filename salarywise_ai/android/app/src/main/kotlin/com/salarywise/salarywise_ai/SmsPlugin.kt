package com.salarywise.salarywise_ai

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.SharedPreferences
import android.os.Handler
import android.os.Looper
import android.telephony.SmsMessage
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/// Channel names used to communicate between Flutter and the native SMS layer.
const val SMS_METHOD_CHANNEL = "com.salarywise.sms_integration"
const val SMS_EVENT_CHANNEL = "com.salarywise.sms_integration/sms_stream"

/// Shared preferences key for the user's SMS integration consent.
const val SMS_PREFS = "salarywise_sms_integration"
const val KEY_SMS_ENABLED = "sms_integration_enabled"

/// Request code for the RECEIVE_SMS runtime permission.
const val SMS_PERMISSION_REQUEST_CODE = 1002

/**
 * Native bridge for SMS-based financial transaction detection.
 *
 * Responsibilities:
 *  - Expose RECEIVE_SMS permission state to Flutter.
 *  - Request the RECEIVE_SMS runtime permission from the hosting Activity.
 *  - Persist the user's SMS integration on/off consent.
 *  - Forward incoming financial SMS messages to Flutter via an EventChannel.
 *
 * All EventChannel emissions are marshalled to the main thread because
 * [EventChannel.EventSink] is not thread-safe and SMS broadcasts arrive on
 * arbitrary binder threads.
 */
class SmsPlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler {

    private lateinit var methodChannel: MethodChannel
    private var eventChannel: EventChannel? = null

    @Volatile private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    private var activity: Activity? = null
    private var applicationContext: Context? = null

    companion object {
        @Volatile private var instance: SmsPlugin? = null

        fun getInstance(): SmsPlugin? = instance
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        instance = this
        applicationContext = binding.applicationContext

        methodChannel = MethodChannel(binding.binaryMessenger, SMS_METHOD_CHANNEL)
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(binding.binaryMessenger, SMS_EVENT_CHANNEL)
        eventChannel?.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                mainHandler.post { eventSink = events }
            }

            override fun onCancel(arguments: Any?) {
                mainHandler.post { eventSink = null }
            }
        })
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        eventChannel = null
        eventSink = null
        instance = null
        applicationContext = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "checkPermission" -> {
                result.success(hasSmsPermission())
            }
            "requestPermission" -> {
                activity?.let { act ->
                    ActivityCompat.requestPermissions(
                        act,
                        arrayOf(Manifest.permission.RECEIVE_SMS),
                        SMS_PERMISSION_REQUEST_CODE
                    )
                    result.success(true)
                } ?: result.error("NO_ACTIVITY", "No activity available to request SMS permission", null)
            }
            "isSmsEnabled" -> {
                result.success(isSmsEnabled())
            }
            "setSmsEnabled" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                setSmsEnabled(enabled)
                result.success(true)
            }
            "getSupportedProviders" -> {
                result.success(listOf(
                    mapOf("id" to "telebirr", "name" to "Telebirr", "supported" to true),
                    mapOf("id" to "cbe", "name" to "Commercial Bank of Ethiopia", "supported" to true),
                    mapOf("id" to "boa", "name" to "Bank of Abyssinia", "supported" to false),
                    mapOf("id" to "awash", "name" to "Awash Bank", "supported" to false),
                    mapOf("id" to "dashen", "name" to "Dashen Bank", "supported" to false),
                ))
            }
            else -> result.notImplemented()
        }
    }

    /// Whether the RECEIVE_SMS permission is currently granted.
    fun hasSmsPermission(): Boolean {
        val ctx = applicationContext ?: return false
        return ContextCompat.checkSelfPermission(ctx, Manifest.permission.RECEIVE_SMS) ==
            android.content.pm.PackageManager.PERMISSION_GRANTED
    }

    /// Whether the user has enabled SMS integration (consent stored locally).
    fun isSmsEnabled(): Boolean {
        val ctx = applicationContext ?: return false
        val prefs: SharedPreferences = ctx.getSharedPreferences(SMS_PREFS, Context.MODE_PRIVATE)
        return prefs.getBoolean(KEY_SMS_ENABLED, false)
    }

    /// Persist the user's SMS integration consent.
    fun setSmsEnabled(enabled: Boolean) {
        val ctx = applicationContext ?: return
        val prefs: SharedPreferences = ctx.getSharedPreferences(SMS_PREFS, Context.MODE_PRIVATE)
        prefs.edit().putBoolean(KEY_SMS_ENABLED, enabled).apply()
    }

    /// Called by [SmsReceiver] when a new SMS arrives. Forwards it to Flutter.
    fun onSmsReceived(sender: String?, body: String?, timestamp: Long) {
        if (!isSmsEnabled()) return
        if (sender.isNullOrEmpty() || body.isNullOrEmpty()) return

        mainHandler.post {
            eventSink?.success(mapOf(
                "sender" to sender,
                "body" to body,
                "timestamp" to timestamp,
            ))
        }
    }
}

/**
 * Broadcast receiver for incoming SMS messages.
 *
 * Registered in AndroidManifest.xml under the android.provider.Telephony.SMS_RECEIVED
 * action. It only forwards messages to Flutter when SMS integration is enabled.
 */
class SmsReceiver : android.content.BroadcastReceiver() {

    override fun onReceive(context: android.content.Context, intent: android.content.Intent) {
        if (intent.action != "android.provider.Telephony.SMS_RECEIVED") return

        val plugin = SmsPlugin.getInstance() ?: return
        if (!plugin.isSmsEnabled()) return

        val bundle = intent.extras ?: return
        val pdus = bundle.get("pdus") as? Array<*> ?: return
        val format = bundle.get("format") as? String

        for (pdu in pdus) {
            val sms: android.telephony.SmsMessage = try {
                when {
                    format != null -> SmsMessage.createFromPdu(pdu as ByteArray, format)
                    else -> SmsMessage.createFromPdu(pdu as ByteArray)
                }
            } catch (e: Exception) {
                continue
            }

            val sender = sms.originatingAddress
            val body = sms.messageBody
            val timestamp = sms.timestampMillis

            plugin.onSmsReceived(sender, body, timestamp)
        }
    }
}
