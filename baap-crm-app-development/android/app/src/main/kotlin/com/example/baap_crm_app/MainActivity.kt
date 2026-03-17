package com.example.baap_crm_app

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.database.Cursor
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.CallLog
import android.provider.ContactsContract
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.yourapp/call_log"
    private val TRIP_CHANNEL = "com.yourapp/trip_service"
    private val REQUEST_CODE_CALL_LOG = 100
    private val REQUEST_CODE_LOCATION = 101

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Call log channel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestPermissions" -> {
                    requestCallLogPermissions(result)
                }
                "getCallLogs" -> {
                    val startDate = call.argument<Long>("startDate") ?: 0L
                    val endDate = call.argument<Long>("endDate") ?: Long.MAX_VALUE
                    getCallLogs(result, startDate, endDate)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        // Trip service channel - Updated with batch API support
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TRIP_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startTripService" -> {
                    val tripId = call.argument<String>("tripId") ?: ""
                    val token = call.argument<String>("token") ?: ""
                    val userId = call.argument<String>("userId") ?: ""
                    val clientId = call.argument<String>("clientId") ?: ""
                    // Updated parameters - 5 मिनिट interval
                    val apiUrl = call.argument<String>("apiUrl") ?: ""
                    val intervalMinutes = call.argument<Int>("intervalMinutes") ?: 5 // Default 5 मिनिट
                    val distanceThresholdMeters = call.argument<Double>("distanceThresholdMeters") ?: 20.0 // Default 20 meters
                    
                    startTripService(tripId, token, userId, clientId, apiUrl, intervalMinutes, distanceThresholdMeters, result)
                }
                "stopTripService" -> {
                    stopTripService(result)
                }
                "updateTripData" -> {
                    val tripId = call.argument<String>("tripId") ?: ""
                    val token = call.argument<String>("token") ?: ""
                    val apiUrl = call.argument<String>("apiUrl") ?: ""
                    updateTripServiceData(tripId, token, apiUrl, result)
                }
                "isServiceRunning" -> {
                    val isRunning = TripLocationService.isServiceRunning
                    result.success(isRunning)
                }
                "requestBatteryOptimization" -> {
                    requestBatteryOptimizationExemption(result)
                }
                // नवीन method - manual sync trigger
                "syncPendingLocations" -> {
                    syncPendingLocations(result)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    // Trip service start करा with updated parameters
    private fun startTripService(
        tripId: String, 
        token: String, 
        userId: String, 
        clientId: String,
        apiUrl: String,
        intervalMinutes: Int,
        distanceThresholdMeters: Double,
        result: MethodChannel.Result
    ) {
        // Location permission check करा
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.ACCESS_FINE_LOCATION), REQUEST_CODE_LOCATION)
            result.error("PERMISSION_DENIED", "Location permission required", null)
            return
        }

        try {
            val serviceIntent = Intent(this, TripLocationService::class.java).apply {
                putExtra("tripId", tripId)
                putExtra("token", token)
                putExtra("userId", userId)
                putExtra("clientId", clientId)
                putExtra("apiUrl", apiUrl)
                putExtra("intervalMinutes", intervalMinutes) // 5 मिनिट interval
                putExtra("distanceThresholdMeters", distanceThresholdMeters.toFloat()) // 20 meters threshold
                action = TripLocationService.ACTION_START_SERVICE
            }
            
            startForegroundService(serviceIntent)
            result.success(true)
        } catch (e: Exception) {
            result.error("SERVICE_ERROR", "Failed to start service: ${e.message}", null)
        }
    }

    private fun stopTripService(result: MethodChannel.Result) {
        try {
            val serviceIntent = Intent(this, TripLocationService::class.java).apply {
                action = TripLocationService.ACTION_STOP_SERVICE
            }
            startService(serviceIntent)
            result.success(true)
        } catch (e: Exception) {
            result.error("SERVICE_ERROR", "Failed to stop service: ${e.message}", null)
        }
    }

    // Trip data update करा
    private fun updateTripServiceData(tripId: String, token: String, apiUrl: String, result: MethodChannel.Result) {
        try {
            val serviceIntent = Intent(this, TripLocationService::class.java).apply {
                putExtra("tripId", tripId)
                putExtra("token", token)
                putExtra("apiUrl", apiUrl)
                action = TripLocationService.ACTION_UPDATE_DATA
            }
            startService(serviceIntent)
            result.success(true)
        } catch (e: Exception) {
            result.error("SERVICE_ERROR", "Failed to update service data: ${e.message}", null)
        }
    }

    // नवीन method - pending locations manually sync करा
    private fun syncPendingLocations(result: MethodChannel.Result) {
        try {
            // Service ला signal पाठवा की manual sync करावे
            val serviceIntent = Intent(this, TripLocationService::class.java).apply {
                action = "SYNC_PENDING_LOCATIONS"
            }
            startService(serviceIntent)
            result.success(true)
        } catch (e: Exception) {
            result.error("SYNC_ERROR", "Failed to sync pending locations: ${e.message}", null)
        }
    }

    // Battery optimization exemption request करा
    private fun requestBatteryOptimizationExemption(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                val powerManager = getSystemService(Context.POWER_SERVICE) as android.os.PowerManager
                val packageName = packageName
                
                if (!powerManager.isIgnoringBatteryOptimizations(packageName)) {
                    val intent = Intent().apply {
                        action = android.provider.Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS
                        data = android.net.Uri.parse("package:$packageName")
                    }
                    startActivity(intent)
                    result.success(false) // User needs to manually allow
                } else {
                    result.success(true) // Already exempted
                }
            } else {
                result.success(true) // Not needed for older versions
            }
        } catch (e: Exception) {
            result.error("BATTERY_ERROR", "Failed to request battery optimization: ${e.message}", null)
        }
    }

    // Call log permissions request करा
    private fun requestCallLogPermissions(result: MethodChannel.Result) {
        val permissionsToRequest = arrayOf(
            Manifest.permission.READ_CALL_LOG,
            Manifest.permission.READ_CONTACTS
        )

        val callLogPermission = ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CALL_LOG)
        val contactsPermission = ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CONTACTS)

        if (callLogPermission == PackageManager.PERMISSION_GRANTED &&
            contactsPermission == PackageManager.PERMISSION_GRANTED) {
            result.success(true)
            return
        }

        ActivityCompat.requestPermissions(this, permissionsToRequest, REQUEST_CODE_CALL_LOG)

        Handler(Looper.getMainLooper()).postDelayed({
            val allGranted = ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CALL_LOG) == PackageManager.PERMISSION_GRANTED &&
                    ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CONTACTS) == PackageManager.PERMISSION_GRANTED
            result.success(allGranted)
        }, 500)
    }

    // Call logs retrieve करा
    private fun getCallLogs(result: MethodChannel.Result, startDate: Long, endDate: Long) {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CALL_LOG) != PackageManager.PERMISSION_GRANTED) {
            result.error("PERMISSION_DENIED", "Call log permission not granted", null)
            return
        }

        val callLogs = ArrayList<Map<String, Any>>()

        val projection = arrayOf(
            CallLog.Calls._ID,
            CallLog.Calls.NUMBER,
            CallLog.Calls.TYPE,
            CallLog.Calls.DATE,
            CallLog.Calls.DURATION,
            CallLog.Calls.CACHED_NAME
        )

        val selection = "${CallLog.Calls.DATE} BETWEEN ? AND ?"
        val selectionArgs = arrayOf(startDate.toString(), endDate.toString())

        val cursor: Cursor? = contentResolver.query(
            CallLog.Calls.CONTENT_URI,
            projection,
            selection,
            selectionArgs,
            "${CallLog.Calls.DATE} DESC"
        )

        cursor?.use { c ->
            val idIndex = c.getColumnIndex(CallLog.Calls._ID)
            val numberIndex = c.getColumnIndex(CallLog.Calls.NUMBER)
            val typeIndex = c.getColumnIndex(CallLog.Calls.TYPE)
            val dateIndex = c.getColumnIndex(CallLog.Calls.DATE)
            val durationIndex = c.getColumnIndex(CallLog.Calls.DURATION)
            val nameIndex = c.getColumnIndex(CallLog.Calls.CACHED_NAME)

            while (c.moveToNext()) {
                val id = if (idIndex != -1) c.getLong(idIndex) else 0
                val number = if (numberIndex != -1) c.getString(numberIndex) ?: "Unknown" else "Unknown"
                val callType = if (typeIndex != -1) c.getInt(typeIndex) else CallLog.Calls.MISSED_TYPE
                val callDate = if (dateIndex != -1) c.getLong(dateIndex) else System.currentTimeMillis()
                val callDuration = if (durationIndex != -1) c.getLong(durationIndex) else 0
                val cachedName = if (nameIndex != -1) c.getString(nameIndex) else null
                val contactName = cachedName ?: getContactName(number)

                val callTypeString = when (callType) {
                    CallLog.Calls.INCOMING_TYPE -> "incoming"
                    CallLog.Calls.OUTGOING_TYPE -> "outgoing"
                    CallLog.Calls.MISSED_TYPE -> "missed"
                    CallLog.Calls.REJECTED_TYPE -> "rejected"
                    CallLog.Calls.BLOCKED_TYPE -> "blocked"
                    CallLog.Calls.VOICEMAIL_TYPE -> "voicemail"
                    CallLog.Calls.ANSWERED_EXTERNALLY_TYPE -> "answered_externally"
                    else -> "unknown"
                }

                val callLogEntry = mapOf(
                    "id" to id,
                    "number" to number,
                    "callType" to callTypeString,
                    "timestamp" to callDate,
                    "duration" to callDuration,
                    "name" to (contactName ?: "Unknown"),
                    "formattedNumber" to formatPhoneNumber(number)
                )

                callLogs.add(callLogEntry)
            }
        }

        result.success(callLogs)
    }

    // Contact name retrieve करा phone number वरून
    private fun getContactName(phoneNumber: String): String? {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CONTACTS) != PackageManager.PERMISSION_GRANTED) {
            return null
        }

        if (phoneNumber.isEmpty()) return null

        val cleanNumber = phoneNumber.replace(Regex("[^0-9+]"), "")
        if (cleanNumber.isEmpty()) return null

        var contactName: String? = null

        val uri = ContactsContract.CommonDataKinds.Phone.CONTENT_URI
        val projection = arrayOf(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME)
        val selection = "${ContactsContract.CommonDataKinds.Phone.NUMBER} LIKE ?"
        val selectionArgs = arrayOf("%$cleanNumber")

        val cursor = contentResolver.query(uri, projection, selection, selectionArgs, null)

        cursor?.use { c ->
            if (c.moveToFirst()) {
                val nameIndex = c.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME)
                if (nameIndex != -1) {
                    contactName = c.getString(nameIndex)
                }
            }
        }

        return contactName
    }

    // Phone number format करा
    private fun formatPhoneNumber(phoneNumber: String): String {
        val cleaned = phoneNumber.replace(Regex("[^0-9+]"), "")
        return when {
            cleaned.length == 10 -> "(${cleaned.substring(0, 3)}) ${cleaned.substring(3, 6)}-${cleaned.substring(6)}"
            cleaned.startsWith("+") && cleaned.length > 8 -> {
                val countryCode = cleaned.substring(0, cleaned.length - 7)
                val restOfNumber = cleaned.substring(cleaned.length - 7)
                "$countryCode ${restOfNumber.substring(0, 3)}-${restOfNumber.substring(3)}"
            }
            else -> phoneNumber
        }
    }
}