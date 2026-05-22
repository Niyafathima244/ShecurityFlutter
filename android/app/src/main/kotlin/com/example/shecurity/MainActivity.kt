package com.example.shecurity

import android.Manifest
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.telephony.SmsManager
import android.telephony.SubscriptionManager
import androidx.core.app.ActivityCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val CHANNEL = "sos_channel"
    private lateinit var methodChannel: MethodChannel
    private val SMS_PERMISSION_CODE = 123
    private val MAX_SOS_COUNT = 2 // Reduced to 2 batches

    private val sentReceivers = mutableMapOf<String, BroadcastReceiver>()
    private val deliveredReceivers = mutableMapOf<String, BroadcastReceiver>()
    private var isSosActive = false
    private var sosCounter = 0
    private var sosHandler: Handler? = null
    private var sosRunnable: Runnable? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)

        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "sendSOS" -> {
                    val phones = call.argument<List<String>>("phoneNumbers")
                    val message = call.argument<String>("message")
                    if (phones == null || message == null) {
                        result.error("INVALID_ARGUMENTS", "Phone numbers or message is null", null)
                        return@setMethodCallHandler
                    }
                    startSOS(phones, message)
                    result.success("SOS started with ${phones.size} contacts")
                }

                "stopSOS" -> {
                    stopSOS()
                    result.success("SOS stopped")
                }

                "checkSmsPermission" -> result.success(hasSmsPermission())

                "requestSmsPermission" -> {
                    requestSmsPermission()
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun startSOS(phoneNumbers: List<String>, message: String) {
        println("🚨 Starting SOS with ${phoneNumbers.size} contacts")
        isSosActive = true
        sosCounter = 0
        sendSOSBatch(phoneNumbers, message)
    }

    private fun stopSOS() {
        println("🛑 Stopping SOS at count $sosCounter")
        isSosActive = false
        sosHandler?.removeCallbacksAndMessages(null)
        sosRunnable = null

        // ✅ Send final count to Flutter
        methodChannel.invokeMethod(
            "onSosStopped",
            mapOf("count" to sosCounter)
        )
    }

    private fun sendSOSBatch(phoneNumbers: List<String>, message: String) {
        if (!isSosActive) return

        // Stop after MAX_SOS_COUNT batches
        if (sosCounter >= MAX_SOS_COUNT) {
            println("✅ Max SOS count reached ($MAX_SOS_COUNT). Stopping SOS.")
            stopSOS()
            return
        }

        sosCounter++
        val updatedMessage = "$message\n🚨 SOS Count: $sosCounter"

        println("📤 Sending SOS Batch #$sosCounter to ${phoneNumbers.size} contacts")
        phoneNumbers.forEach { phone ->
            sendSingleSMS(phone, updatedMessage)
        }

        // Schedule next batch with 30-second delay
        sosHandler = Handler(mainLooper)
        sosRunnable = Runnable {
            if (isSosActive) sendSOSBatch(phoneNumbers, message)
        }
        sosHandler?.postDelayed(sosRunnable!!, 30000) // 30 seconds
    }

    private fun hasSmsPermission(): Boolean =
        ActivityCompat.checkSelfPermission(
            this,
            Manifest.permission.SEND_SMS
        ) == PackageManager.PERMISSION_GRANTED

    private fun requestSmsPermission() {
        ActivityCompat.requestPermissions(
            this,
            arrayOf(Manifest.permission.SEND_SMS),
            SMS_PERMISSION_CODE
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == SMS_PERMISSION_CODE) {
            val granted =
                grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            methodChannel.invokeMethod("onPermissionResult", granted)
        }
    }

    private fun getSmsManager(): SmsManager =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            getSystemService(SubscriptionManager::class.java)?.let { subManager ->
                subManager.activeSubscriptionInfoList
                    ?.firstOrNull()
                    ?.subscriptionId
                    ?.let { SmsManager.getSmsManagerForSubscriptionId(it) }
            } ?: SmsManager.getDefault()
        } else {
            SmsManager.getDefault()
        }

    private fun sendSingleSMS(phoneNumber: String, message: String) {
        if (!hasSmsPermission()) {
            methodChannel.invokeMethod(
                "smsError",
                "SMS permission not granted for $phoneNumber"
            )
            return
        }

        val uniqueId = System.currentTimeMillis().toString()
        val sentAction = "SMS_SENT_$uniqueId"
        val deliveredAction = "SMS_DELIVERED_$uniqueId"

        val sentIntent = createPendingIntent(sentAction, uniqueId.hashCode())
        val deliveredIntent =
            createPendingIntent(deliveredAction, (uniqueId + "_delivered").hashCode())

        val sentReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (resultCode) {
                    RESULT_OK -> methodChannel.invokeMethod(
                        "smsSent",
                        mapOf("phone" to phoneNumber, "count" to sosCounter)
                    )
                    else -> methodChannel.invokeMethod(
                        "smsFailed",
                        mapOf(
                            "phone" to phoneNumber,
                            "count" to sosCounter,
                            "error" to "Error code: $resultCode"
                        )
                    )
                }
                unregisterReceiver(this)
                sentReceivers.remove(sentAction)
            }
        }

        val deliveredReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (resultCode) {
                    RESULT_OK -> methodChannel.invokeMethod(
                        "smsDelivered",
                        mapOf("phone" to phoneNumber, "count" to sosCounter)
                    )
                    else -> methodChannel.invokeMethod(
                        "smsNotDelivered",
                        mapOf("phone" to phoneNumber, "count" to sosCounter)
                    )
                }
                unregisterReceiver(this)
                deliveredReceivers.remove(deliveredAction)
            }
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            registerReceiver(sentReceiver, IntentFilter(sentAction), Context.RECEIVER_NOT_EXPORTED)
            registerReceiver(
                deliveredReceiver,
                IntentFilter(deliveredAction),
                Context.RECEIVER_NOT_EXPORTED
            )
        } else {
            registerReceiver(sentReceiver, IntentFilter(sentAction))
            registerReceiver(deliveredReceiver, IntentFilter(deliveredAction))
        }

        sentReceivers[sentAction] = sentReceiver
        deliveredReceivers[deliveredAction] = deliveredReceiver

        try {
            val smsManager = getSmsManager()
            if (message.length > 160) {
                val parts = smsManager.divideMessage(message)
                smsManager.sendMultipartTextMessage(
                    phoneNumber,
                    null,
                    parts,
                    arrayListOf(sentIntent),
                    arrayListOf(deliveredIntent)
                )
            } else {
                smsManager.sendTextMessage(
                    phoneNumber,
                    null,
                    message,
                    sentIntent,
                    deliveredIntent
                )
            }
            methodChannel.invokeMethod(
                "smsInitiated",
                mapOf("phone" to phoneNumber, "count" to sosCounter)
            )
        } catch (e: Exception) {
            methodChannel.invokeMethod(
                "smsError",
                "Failed to send SMS to $phoneNumber: ${e.message}"
            )
            cleanupReceivers(sentAction, deliveredAction)
        }
    }

    private fun createPendingIntent(action: String, requestCode: Int): PendingIntent {
        val intent = Intent(action)
        val flags =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M)
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            else PendingIntent.FLAG_UPDATE_CURRENT
        return PendingIntent.getBroadcast(this, requestCode, intent, flags)
    }

    private fun cleanupReceivers(sentAction: String, deliveredAction: String) {
        sentReceivers[sentAction]?.let { try { unregisterReceiver(it) } catch (_: Exception) {} }
        deliveredReceivers[deliveredAction]?.let { try { unregisterReceiver(it) } catch (_: Exception) {} }
        sentReceivers.remove(sentAction)
        deliveredReceivers.remove(deliveredAction)
    }

    override fun onDestroy() {
        super.onDestroy()
        stopSOS()
        sentReceivers.values.forEach { try { unregisterReceiver(it) } catch (_: Exception) {} }
        deliveredReceivers.values.forEach { try { unregisterReceiver(it) } catch (_: Exception) {} }
        sentReceivers.clear()
        deliveredReceivers.clear()
    }
}
