package com.salarywise.salarywise_ai

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Telephony
import android.telephony.SmsMessage
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import org.json.JSONArray
import org.json.JSONObject

const val SMS_METHOD_CHANNEL = "com.salarywise.sms_integration"
const val SMS_EVENT_CHANNEL = "com.salarywise.sms_integration/sms_stream"
const val SMS_PREFS = "salarywise_sms_integration"
const val KEY_SMS_ENABLED = "sms_integration_enabled"
const val KEY_SMS_PENDING_QUEUE = "sms_pending_queue"
const val KEY_SMS_PERMISSION_REQUESTED = "sms_permission_requested"
const val KEY_READ_SMS_PERMISSION_REQUESTED = "read_sms_permission_requested"
const val KEY_NOTIFICATION_PERMISSION_REQUESTED = "notification_permission_requested"
const val SMS_PERMISSION_REQUEST_CODE = 1002
const val READ_SMS_PERMISSION_REQUEST_CODE = 1003
const val NOTIFICATION_PERMISSION_REQUEST_CODE = 1004

class SmsPlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler, PluginRegistry.RequestPermissionsResultListener {

    private lateinit var methodChannel: MethodChannel
    private var eventChannel: EventChannel? = null
    @Volatile private var eventSink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())
    private var activity: Activity? = null
    private var applicationContext: Context? = null
    private var pendingPermissionResult: MethodChannel.Result? = null

    companion object {
        @Volatile private var instance: SmsPlugin? = null
        private val queueLock = Any()
        fun getInstance(): SmsPlugin? = instance

        fun prefs(context: Context): SharedPreferences =
            context.getSharedPreferences(SMS_PREFS, Context.MODE_PRIVATE)

        fun isSmsEnabled(context: Context): Boolean =
            prefs(context).getBoolean(KEY_SMS_ENABLED, false)

        fun persistSms(context: Context, sender: String, body: String, timestamp: Long) {
            synchronized(queueLock) {
                val p = prefs(context)
                val arr = try { JSONArray(p.getString(KEY_SMS_PENDING_QUEUE, "[]")) } catch (_: Exception) { JSONArray() }
                // dedupe by sender+timestamp+body hash
                val key = "${sender}|${timestamp}|${body.hashCode()}"
                for (i in 0 until arr.length()) {
                    val o = arr.optJSONObject(i) ?: continue
                    if (o.optString("key") == key) return
                }
                val obj = JSONObject()
                obj.put("key", key)
                obj.put("sender", sender)
                obj.put("body", body)
                obj.put("timestamp", timestamp)
                arr.put(obj)
                // cap queue to avoid unbounded growth
                val trimmed = if (arr.length() > 200) {
                    val n = JSONArray()
                    for (i in (arr.length() - 200) until arr.length()) n.put(arr.get(i))
                    n
                } else arr
                p.edit().putString(KEY_SMS_PENDING_QUEUE, trimmed.toString()).commit()
            }
        }

        fun drainPersisted(context: Context): List<Map<String, Any>> {
            synchronized(queueLock) {
                val p = prefs(context)
                val arr = try { JSONArray(p.getString(KEY_SMS_PENDING_QUEUE, "[]")) } catch (_: Exception) { JSONArray() }
                if (arr.length() == 0) return emptyList()
                val out = mutableListOf<Map<String, Any>>()
                for (i in 0 until arr.length()) {
                    val o = arr.optJSONObject(i) ?: continue
                    out.add(mapOf(
                        "key" to o.optString("key"),
                        "sender" to o.optString("sender"),
                        "body" to o.optString("body"),
                        "timestamp" to o.optLong("timestamp", 0L)
                    ))
                }
                // Do NOT delete here. Flutter must ack each item after successful DB persistence.
                return out
            }
        }

        fun ackPersisted(context: Context, keys: List<String>) {
            if (keys.isEmpty()) return
            synchronized(queueLock) {
                val p = prefs(context)
                val arr = try { JSONArray(p.getString(KEY_SMS_PENDING_QUEUE, "[]")) } catch (_: Exception) { JSONArray() }
                if (arr.length() == 0) return
                val keySet = keys.toSet()
                val remaining = JSONArray()
                for (i in 0 until arr.length()) {
                    val o = arr.optJSONObject(i) ?: continue
                    val k = o.optString("key")
                    if (!keySet.contains(k)) remaining.put(o)
                }
                p.edit().putString(KEY_SMS_PENDING_QUEUE, remaining.toString()).commit()
            }
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        instance = this
        applicationContext = binding.applicationContext
        methodChannel = MethodChannel(binding.binaryMessenger, SMS_METHOD_CHANNEL)
        methodChannel.setMethodCallHandler(this)
        eventChannel = EventChannel(binding.binaryMessenger, SMS_EVENT_CHANNEL)
        eventChannel?.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
                eventSink = events
                // Do not auto-drain here; Dart drains explicitly and acks after DB persistence.
            }
            override fun onCancel(arguments: Any?) { eventSink = null }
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
        binding.addRequestPermissionsResultListener(this)
    }
    override fun onDetachedFromActivityForConfigChanges() { activity = null }
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
        binding.addRequestPermissionsResultListener(this)
    }
    override fun onDetachedFromActivity() { activity = null }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray): Boolean {
        val perm = when (requestCode) {
            SMS_PERMISSION_REQUEST_CODE -> Manifest.permission.RECEIVE_SMS
            READ_SMS_PERMISSION_REQUEST_CODE -> Manifest.permission.READ_SMS
            NOTIFICATION_PERMISSION_REQUEST_CODE -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) Manifest.permission.POST_NOTIFICATIONS else return false
            else -> return false
        }
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        val act = activity
        val showRationale = act != null && ActivityCompat.shouldShowRequestPermissionRationale(act, perm)
        val status = when {
            granted -> "granted"
            !showRationale -> "permanentlyDenied"
            else -> "denied"
        }
        val payload = getPermissionStatus().toMutableMap()
        payload["granted"] = granted
        payload["status"] = status
        pendingPermissionResult?.success(payload)
        pendingPermissionResult = null
        return true
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "checkPermission" -> result.success(hasSmsPermission())
            "getPermissionStatus" -> result.success(getPermissionStatus())
            "requestPermission" -> {
                val act = activity
                if (act == null) {
                    result.error("NO_ACTIVITY", "No activity available to request SMS permission", null)
                    return
                }
                if (hasReceiveSmsPermission()) {
                    val payload = getPermissionStatus().toMutableMap()
                    payload["granted"] = true
                    payload["status"] = "granted"
                    result.success(payload)
                    return
                }
                val ctx = applicationContext
                if (ctx != null) prefs(ctx).edit().putBoolean(KEY_SMS_PERMISSION_REQUESTED, true).apply()
                pendingPermissionResult = result
                ActivityCompat.requestPermissions(
                    act,
                    arrayOf(Manifest.permission.RECEIVE_SMS),
                    SMS_PERMISSION_REQUEST_CODE
                )
            }
            "requestReadInboxPermission" -> {
                val act = activity
                if (act == null) {
                    result.error("NO_ACTIVITY", "No activity available to request READ_SMS permission", null)
                    return
                }
                if (hasReadSmsPermission()) {
                    val payload = getPermissionStatus().toMutableMap()
                    payload["granted"] = true
                    payload["status"] = "granted"
                    result.success(payload)
                    return
                }
                val ctx = applicationContext
                if (ctx != null) prefs(ctx).edit().putBoolean(KEY_READ_SMS_PERMISSION_REQUESTED, true).apply()
                pendingPermissionResult = result
                ActivityCompat.requestPermissions(
                    act,
                    arrayOf(Manifest.permission.READ_SMS),
                    READ_SMS_PERMISSION_REQUEST_CODE
                )
            }
            "requestNotificationPermission" -> {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                    val payload = getPermissionStatus().toMutableMap()
                    payload["granted"] = true
                    payload["status"] = "granted"
                    result.success(payload)
                    return
                }
                val act = activity
                if (act == null) {
                    result.error("NO_ACTIVITY", "No activity available to request notification permission", null)
                    return
                }
                if (hasNotificationPermission()) {
                    val payload = getPermissionStatus().toMutableMap()
                    payload["granted"] = true
                    payload["status"] = "granted"
                    result.success(payload)
                    return
                }
                val ctx = applicationContext
                if (ctx != null) prefs(ctx).edit().putBoolean(KEY_NOTIFICATION_PERMISSION_REQUESTED, true).apply()
                pendingPermissionResult = result
                ActivityCompat.requestPermissions(
                    act,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    NOTIFICATION_PERMISSION_REQUEST_CODE
                )
            }
            "isSmsEnabled" -> result.success(isSmsEnabledLocal())
            "setSmsEnabled" -> {
                val enabled = call.argument<Boolean>("enabled") ?: false
                setSmsEnabledLocal(enabled)
                result.success(true)
            }
            "drainPendingSms" -> {
                val ctx = applicationContext
                if (ctx == null) { result.success(emptyList<Map<String, Any>>()); return }
                result.success(drainPersisted(ctx))
            }
            "ackSms" -> {
                val ctx = applicationContext
                if (ctx == null) { result.success(false); return }
                val key = call.argument<String>("key")
                val keys = call.argument<List<String>>("keys")
                val toAck = mutableListOf<String>()
                if (!key.isNullOrBlank()) toAck.add(key)
                if (keys != null) toAck.addAll(keys.filter { !it.isNullOrBlank() })
                ackPersisted(ctx, toAck)
                result.success(true)
            }
            "readInbox" -> {
                val ctx = applicationContext
                if (ctx == null) { result.success(emptyList<Map<String, Any>>()); return }
                if (!hasReadSmsPermission()) {
                    result.error("PERMISSION_DENIED", "READ_SMS permission not granted", null)
                    return
                }
                val limit = (call.argument<Int>("limit") ?: 300).coerceIn(1, 2000)
                val sinceMs = (call.argument<Number>("sinceMs")?.toLong()) ?: 0L
                val ascending = call.argument<Boolean>("ascending") ?: false
                result.success(readInboxMessages(ctx, limit, sinceMs, ascending))
            }
            "openAppSettings" -> {
                val ctx = applicationContext
                if (ctx == null) { result.success(false); return }
                val intent = Intent(android.provider.Settings.ACTION_APPLICATION_DETAILS_SETTINGS)
                intent.data = android.net.Uri.fromParts("package", ctx.packageName, null)
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                ctx.startActivity(intent)
                result.success(true)
            }            "getSupportedProviders" -> {
                result.success(listOf(
                    mapOf("id" to "telebirr", "name" to "Telebirr", "supported" to true, "enabled" to true),
                    mapOf("id" to "cbe", "name" to "Commercial Bank of Ethiopia", "supported" to true, "enabled" to true),
                    mapOf("id" to "awash", "name" to "Awash Bank", "supported" to true, "enabled" to true),
                    mapOf("id" to "boa", "name" to "Bank of Abyssinia", "supported" to false, "enabled" to false),
                    mapOf("id" to "dashen", "name" to "Dashen Bank", "supported" to false, "enabled" to false)
                ))
            }
            else -> result.notImplemented()
        }
    }

    private fun readInboxMessages(context: Context, limit: Int, sinceMs: Long, ascending: Boolean = false): List<Map<String, Any>> {
        val out = mutableListOf<Map<String, Any>>()
        val uri = Uri.parse("content://sms/inbox")
        val projection = arrayOf("_id", "address", "body", "date")
        val selection = if (sinceMs > 0) "date>=?" else null
        val selectionArgs = if (sinceMs > 0) arrayOf(sinceMs.toString()) else null
        val sortOrder = if (ascending) "date ASC" else "date DESC"
        val cursor = context.contentResolver.query(uri, projection, selection, selectionArgs, sortOrder) ?: return out
        cursor.use {
            val idIdx = it.getColumnIndex("_id")
            val addrIdx = it.getColumnIndex("address")
            val bodyIdx = it.getColumnIndex("body")
            val dateIdx = it.getColumnIndex("date")
            var count = 0
            while (it.moveToNext() && count < limit) {
                val sender = if (addrIdx >= 0) it.getString(addrIdx) ?: "" else ""
                val body = if (bodyIdx >= 0) it.getString(bodyIdx) ?: "" else ""
                val ts = if (dateIdx >= 0) it.getLong(dateIdx) else 0L
                val id = if (idIdx >= 0) it.getString(idIdx) ?: "" else ""
                if (sender.isBlank() || body.isBlank()) continue
                out.add(mapOf("id" to id, "sender" to sender, "body" to body, "timestamp" to ts))
                count++
            }
        }
        return out
    }

    fun hasReceiveSmsPermission(): Boolean {
        val ctx = applicationContext ?: return false
        return ContextCompat.checkSelfPermission(ctx, Manifest.permission.RECEIVE_SMS) == PackageManager.PERMISSION_GRANTED
    }

    fun hasSmsPermission(): Boolean = hasReceiveSmsPermission()

    fun hasReadSmsPermission(): Boolean {
        val ctx = applicationContext ?: return false
        return ContextCompat.checkSelfPermission(ctx, Manifest.permission.READ_SMS) == PackageManager.PERMISSION_GRANTED
    }

    fun hasNotificationPermission(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return true
        val ctx = applicationContext ?: return false
        return ContextCompat.checkSelfPermission(ctx, Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED
    }

    private fun permissionState(perm: String, requestedKey: String, granted: Boolean): String {
        if (granted) return "granted"
        val ctx = applicationContext ?: return "unavailable"
        val requested = prefs(ctx).getBoolean(requestedKey, false)
        if (!requested) return "notRequested"
        val act = activity
        val showRationale = act != null && ActivityCompat.shouldShowRequestPermissionRationale(act, perm)
        return if (showRationale) "denied" else "permanentlyDenied"
    }

    fun getPermissionStatus(): Map<String, Any> {
        if (applicationContext == null) {
            return mapOf(
                "granted" to false,
                "status" to "unavailable",
                "canReadInbox" to false,
                "canReceiveNew" to false,
                "readGranted" to false,
                "receiveGranted" to false,
                "receiveStatus" to "unavailable",
                "readStatus" to "unavailable",
                "notificationGranted" to false,
                "notificationStatus" to "unavailable"
            )
        }
        val receive = hasReceiveSmsPermission()
        val read = hasReadSmsPermission()
        val notif = hasNotificationPermission()
        val receiveStatus = permissionState(Manifest.permission.RECEIVE_SMS, KEY_SMS_PERMISSION_REQUESTED, receive)
        val readStatus = permissionState(Manifest.permission.READ_SMS, KEY_READ_SMS_PERMISSION_REQUESTED, read)
        val notifStatus = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            permissionState(Manifest.permission.POST_NOTIFICATIONS, KEY_NOTIFICATION_PERMISSION_REQUESTED, notif)
        } else "granted"
        return mapOf(
            "granted" to receive,
            "status" to receiveStatus,
            "canReadInbox" to read,
            "canReceiveNew" to receive,
            "readGranted" to read,
            "receiveGranted" to receive,
            "receiveStatus" to receiveStatus,
            "readStatus" to readStatus,
            "notificationGranted" to notif,
            "notificationStatus" to notifStatus
        )
    }

    fun isSmsEnabledLocal(): Boolean {
        val ctx = applicationContext ?: return false
        return isSmsEnabled(ctx)
    }

    fun setSmsEnabledLocal(enabled: Boolean) {
        val ctx = applicationContext ?: return
        prefs(ctx).edit().putBoolean(KEY_SMS_ENABLED, enabled).apply()
    }

    fun onSmsReceived(sender: String?, body: String?, timestamp: Long) {
        if (!isSmsEnabledLocal()) return
        if (sender.isNullOrEmpty() || body.isNullOrEmpty()) return
        val ctx = applicationContext
        val key = "${sender}|${timestamp}|${body.hashCode()}"
        if (ctx != null) {
            // Persist first for durability. Ack happens only after Flutter confirms DB persistence.
            persistSms(ctx, sender, body, timestamp)
        }
        mainHandler.post {
            eventSink?.success(mapOf("key" to key, "sender" to sender, "body" to body, "timestamp" to timestamp))
        }
    }
}

class SmsReceiver : android.content.BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION &&
            intent.action != "android.provider.Telephony.SMS_RECEIVED") return
        if (!SmsPlugin.isSmsEnabled(context)) return

        val messages = try {
            Telephony.Sms.Intents.getMessagesFromIntent(intent)
        } catch (_: Exception) {
            // Fallback manual parsing
            val bundle = intent.extras ?: return
            val pdus = bundle.get("pdus") as? Array<*> ?: return
            val format = bundle.getString("format")
            pdus.mapNotNull { pdu ->
                try {
                    val bytes = pdu as ByteArray
                    @Suppress("DEPRECATION")
                    if (format != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        SmsMessage.createFromPdu(bytes, format)
                    } else {
                        @Suppress("DEPRECATION")
                        SmsMessage.createFromPdu(bytes)
                    }
                } catch (_: Exception) { null }
            }.toTypedArray()
        }
        if (messages.isEmpty()) return

        // Group multipart parts by sender+timestamp bucket.
        val grouped = linkedMapOf<String, StringBuilder>()
        val meta = linkedMapOf<String, Pair<String, Long>>()
        for (sms in messages) {
            val sender = sms.originatingAddress ?: continue
            val body = sms.messageBody ?: continue
            val ts = sms.timestampMillis
            val key = "${sender}|${ts / 2000}" // 2s bucket for multipart
            grouped.getOrPut(key) { StringBuilder() }.append(body)
            meta[key] = Pair(sender, ts)
        }

        for ((key, bodyBuilder) in grouped) {
            val (sender, ts) = meta[key] ?: continue
            val body = bodyBuilder.toString()
            if (body.isBlank()) continue
            // Persist regardless of Flutter engine availability.
            try { SmsPlugin.persistSms(context.applicationContext, sender, body, ts) } catch (_: Exception) {}
            // Also try live delivery if plugin is alive.
            try { SmsPlugin.getInstance()?.onSmsReceived(sender, body, ts) } catch (_: Exception) {}
        }
    }
}
