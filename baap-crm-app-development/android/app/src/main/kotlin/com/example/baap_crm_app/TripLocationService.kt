package com.example.baap_crm_app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.util.Log
import androidx.core.app.NotificationCompat
import org.json.JSONArray
import org.json.JSONObject
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.*
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledExecutorService
import java.util.concurrent.ScheduledFuture
import java.util.concurrent.TimeUnit
import kotlin.math.*

class TripLocationService : Service(), LocationListener {
    
    companion object {
        const val ACTION_START_SERVICE = "START_SERVICE"
        const val ACTION_STOP_SERVICE = "STOP_SERVICE"
        const val ACTION_UPDATE_DATA = "UPDATE_DATA"
        const val NOTIFICATION_ID = 1001
        const val CHANNEL_ID = "TripLocationChannel"
        var isServiceRunning = false
        private const val PREFS_NAME = "TripServicePrefs"
        private const val LOCATIONS_PREFS_NAME = "LocationsStorage"
        private const val TAG = "TripLocationService"
        
        // Updated constants - 5 मिनिट API calls
        private const val API_CALL_INTERVAL_MINUTES = 5 // 5 मिनिट
        private const val DISTANCE_THRESHOLD_METERS = 20.0 // 20 meters
        private const val LOCATION_UPDATE_INTERVAL = 60000L // 1 मिनिट location updates
        private const val LOCATION_UPDATE_DISTANCE = 10.0f // 10 meters
        
        // Local storage keys
        private const val KEY_PENDING_LOCATIONS = "pending_locations"
        private const val KEY_LAST_API_CALL_TIME = "last_api_call_time"
        private const val KEY_LOCATION_COUNT = "location_count"
    }

    private lateinit var locationManager: LocationManager
    private val handler = Handler(Looper.getMainLooper())
    private var executor: ScheduledExecutorService? = null
    private var periodicTask: ScheduledFuture<*>? = null
    private var apiCallTask: ScheduledFuture<*>? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private lateinit var sharedPrefs: SharedPreferences
    private lateinit var locationsPrefs: SharedPreferences
    
    // Trip data
    private var tripId: String = ""
    private var token: String = ""
    private var userId: String = ""
    private var clientId: String = ""
    private var apiUrl: String = ""
    private var intervalMinutes: Int = API_CALL_INTERVAL_MINUTES
    private var distanceThresholdMeters: Float = DISTANCE_THRESHOLD_METERS.toFloat()
    
    // Location tracking
    private var currentLatitude: Double = 0.0
    private var currentLongitude: Double = 0.0
    private var lastLocationTime: Long = 0
    private var pendingLocationsCount: Int = 0
    private var totalDistanceTraveled: Float = 0.0f
    private var isFirstLocationSet: Boolean = false
    private var firstLocationLatitude: Double = 0.0
    private var firstLocationLongitude: Double = 0.0

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "Service onCreate called")
        
        createNotificationChannel()
        locationManager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        executor = Executors.newScheduledThreadPool(2) // 2 threads for location and API calls
        sharedPrefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        locationsPrefs = getSharedPreferences(LOCATIONS_PREFS_NAME, Context.MODE_PRIVATE)
        
        // Wake lock acquire करा
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        wakeLock = powerManager.newWakeLock(
            PowerManager.PARTIAL_WAKE_LOCK,
            "TripService::WakeLock"
        )
        wakeLock?.acquire(2*60*60*1000L) // 2 hours max
        
        // Load pending locations count
        pendingLocationsCount = locationsPrefs.getInt(KEY_LOCATION_COUNT, 0)
        Log.d(TAG, "Service created with $pendingLocationsCount pending locations")
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "onStartCommand called with action: ${intent?.action}")
        
        when (intent?.action) {
            ACTION_START_SERVICE -> {
                tripId = intent.getStringExtra("tripId") ?: ""
                token = intent.getStringExtra("token") ?: ""
                userId = intent.getStringExtra("userId") ?: ""
                clientId = intent.getStringExtra("clientId") ?: ""
                apiUrl = intent.getStringExtra("apiUrl") ?: ""
                intervalMinutes = intent.getIntExtra("intervalMinutes", API_CALL_INTERVAL_MINUTES)
                distanceThresholdMeters = intent.getFloatExtra("distanceThresholdMeters", DISTANCE_THRESHOLD_METERS.toFloat())
                
                Log.d(TAG, "Configuration: apiUrl=$apiUrl, intervalMinutes=${intervalMinutes}min, distanceThreshold=${distanceThresholdMeters}m")
                
                saveServiceData()
                startTripTracking()
            }
            ACTION_STOP_SERVICE -> {
                stopTripTracking()
            }
            ACTION_UPDATE_DATA -> {
                tripId = intent.getStringExtra("tripId") ?: tripId
                token = intent.getStringExtra("token") ?: token
                apiUrl = intent.getStringExtra("apiUrl") ?: apiUrl
                saveServiceData()
            }
            else -> {
                // Service restart झाली असेल तर data restore करा
                restoreServiceData()
                if (tripId.isNotEmpty()) {
                    startTripTracking()
                }
            }
        }
        
        return START_STICKY
    }

    private fun saveServiceData() {
        sharedPrefs.edit().apply {
            putString("tripId", tripId)
            putString("token", token)
            putString("userId", userId)
            putString("clientId", clientId)
            putString("apiUrl", apiUrl)
            putInt("intervalMinutes", intervalMinutes)
            putFloat("distanceThresholdMeters", distanceThresholdMeters)
            putBoolean("isActive", true)
            apply()
        }
        Log.d(TAG, "Service data saved")
    }

    private fun restoreServiceData() {
        tripId = sharedPrefs.getString("tripId", "") ?: ""
        token = sharedPrefs.getString("token", "") ?: ""
        userId = sharedPrefs.getString("userId", "") ?: ""
        clientId = sharedPrefs.getString("clientId", "") ?: ""
        apiUrl = sharedPrefs.getString("apiUrl", "") ?: ""
        intervalMinutes = sharedPrefs.getInt("intervalMinutes", API_CALL_INTERVAL_MINUTES)
        distanceThresholdMeters = sharedPrefs.getFloat("distanceThresholdMeters", DISTANCE_THRESHOLD_METERS.toFloat())
        val isActive = sharedPrefs.getBoolean("isActive", false)
        
        // Load pending locations count
        pendingLocationsCount = locationsPrefs.getInt(KEY_LOCATION_COUNT, 0)
        
        Log.d(TAG, "Service data restored - tripId: $tripId, isActive: $isActive, pendingLocations: $pendingLocationsCount")
    }

    private fun clearServiceData() {
        sharedPrefs.edit().clear().apply()
        Log.d(TAG, "Service data cleared")
    }

    private fun startTripTracking() {
        if (tripId.isEmpty()) {
            Log.e(TAG, "Cannot start tracking - tripId is empty")
            return
        }
        
        if (apiUrl.isEmpty()) {
            Log.e(TAG, "Cannot start tracking - apiUrl is empty")
            return
        }
        
        isServiceRunning = true
        Log.d(TAG, "Starting trip tracking for tripId: $tripId")
        
        // Foreground service start करा
        startForeground(NOTIFICATION_ID, createNotification("Trip tracking started..."))
        
        try {
            // Location updates request करा
            if (locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
                locationManager.requestLocationUpdates(
                    LocationManager.GPS_PROVIDER,
                    LOCATION_UPDATE_INTERVAL,
                    LOCATION_UPDATE_DISTANCE,
                    this
                )
                Log.d(TAG, "GPS location updates requested")
            }
            
            if (locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
                locationManager.requestLocationUpdates(
                    LocationManager.NETWORK_PROVIDER,
                    LOCATION_UPDATE_INTERVAL,
                    LOCATION_UPDATE_DISTANCE,
                    this
                )
                Log.d(TAG, "Network location updates requested")
            }
            
            // Get last known location
            getLastKnownLocation()
            
            // Start periodic API calls (5 मिनिट interval)
            startPeriodicApiCalls()
            
            updateNotification("Trip tracking active - $pendingLocationsCount locations pending")
            
        } catch (e: SecurityException) {
            Log.e(TAG, "Location permission not granted: ${e.message}")
            updateNotification("Location permission not granted")
        }
    }

    private fun getLastKnownLocation() {
        try {
            val gpsLocation = locationManager.getLastKnownLocation(LocationManager.GPS_PROVIDER)
            val networkLocation = locationManager.getLastKnownLocation(LocationManager.NETWORK_PROVIDER)
            
            val bestLocation = when {
                gpsLocation != null && networkLocation != null -> {
                    if (gpsLocation.time > networkLocation.time) gpsLocation else networkLocation
                }
                gpsLocation != null -> gpsLocation
                networkLocation != null -> networkLocation
                else -> null
            }
            
            bestLocation?.let {
                currentLatitude = it.latitude
                currentLongitude = it.longitude
                lastLocationTime = System.currentTimeMillis()
                
                if (!isFirstLocationSet) {
                    firstLocationLatitude = currentLatitude
                    firstLocationLongitude = currentLongitude
                    isFirstLocationSet = true
                    Log.d(TAG, "First location set: $currentLatitude, $currentLongitude")
                }
                
                // Store this location
                storeLocationData(currentLatitude, currentLongitude)
                
                Log.d(TAG, "Last known location stored: $currentLatitude, $currentLongitude")
            }
        } catch (e: SecurityException) {
            Log.e(TAG, "Error getting last known location: ${e.message}")
        }
    }

    private fun stopTripTracking() {
        Log.d(TAG, "Stopping trip tracking")
        isServiceRunning = false
        
        // Send any remaining locations before stopping
        sendPendingLocationsToServer()
        
        // Location updates बंद करा
        try {
            locationManager.removeUpdates(this)
            Log.d(TAG, "Location updates removed")
        } catch (e: SecurityException) {
            Log.e(TAG, "Error removing location updates: ${e.message}")
        }
        
        // Periodic tasks बंद करा
        stopPeriodicTasks()
        
        // Clear data
        clearServiceData()
        clearStoredLocations()
        
        // Wake lock release करा
        wakeLock?.let {
            if (it.isHeld) {
                it.release()
            }
        }
        
        // Service बंद करा
        stopForeground(true)
        stopSelf()
    }

    // ======================================
    // LOCAL STORAGE METHODS
    // ======================================

    private fun storeLocationData(latitude: Double, longitude: Double) {
        try {
            val locationData = JSONObject().apply {
                put("trip_id", tripId)
                put("latitude", latitude)
                put("longitude", longitude)
                put("timestamp", SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", Locale.getDefault()).format(Date()))
                put("user_id", userId)
                put("client_id", clientId)
            }
            
            // Get existing locations
            val existingLocations = locationsPrefs.getString(KEY_PENDING_LOCATIONS, "[]")
            val locationsArray = JSONArray(existingLocations)
            
            // Add new location
            locationsArray.put(locationData)
            
            // Save back to preferences
            locationsPrefs.edit().apply {
                putString(KEY_PENDING_LOCATIONS, locationsArray.toString())
                putInt(KEY_LOCATION_COUNT, locationsArray.length())
                apply()
            }
            
            pendingLocationsCount = locationsArray.length()
            
            Log.d(TAG, "Location stored locally: $pendingLocationsCount total pending")
            
            // Update notification
            updateNotification("Tracking - $pendingLocationsCount locations stored")
            
        } catch (e: Exception) {
            Log.e(TAG, "Error storing location data: ${e.message}")
        }
    }

    private fun getPendingLocations(): JSONArray {
        return try {
            val locationsString = locationsPrefs.getString(KEY_PENDING_LOCATIONS, "[]")
            JSONArray(locationsString ?: "[]")
        } catch (e: Exception) {
            Log.e(TAG, "Error getting pending locations: ${e.message}")
            JSONArray()
        }
    }

    private fun clearStoredLocations() {
        try {
            locationsPrefs.edit().apply {
                remove(KEY_PENDING_LOCATIONS)
                remove(KEY_LOCATION_COUNT)
                remove(KEY_LAST_API_CALL_TIME)
                apply()
            }
            pendingLocationsCount = 0
            Log.d(TAG, "Stored locations cleared")
        } catch (e: Exception) {
            Log.e(TAG, "Error clearing stored locations: ${e.message}")
        }
    }

    // ======================================
    // PERIODIC API CALLS
    // ======================================

    private fun startPeriodicApiCalls() {
        // Cancel existing task
        apiCallTask?.cancel(false)
        
        // Start new periodic task for API calls
        apiCallTask = executor?.scheduleAtFixedRate({
            try {
                if (isServiceRunning && tripId.isNotEmpty()) {
                    sendPendingLocationsToServer()
                } else {
                    Log.d(TAG, "Skipping API call - service not running or tripId empty")
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error in periodic API call: ${e.message}")
            }
        }, 1, intervalMinutes.toLong(), TimeUnit.MINUTES) // 1 मिनिट delay, then every intervalMinutes
        
        Log.d(TAG, "Periodic API calls started - every $intervalMinutes minutes")
    }

    private fun stopPeriodicTasks() {
        periodicTask?.cancel(false)
        apiCallTask?.cancel(false)
        executor?.shutdown()
        Log.d(TAG, "Periodic tasks stopped")
    }

    private fun sendPendingLocationsToServer() {
        if (tripId.isEmpty() || apiUrl.isEmpty()) {
            Log.d(TAG, "Skipping API call - tripId or apiUrl is empty")
            return
        }
        
        val pendingLocations = getPendingLocations()
        if (pendingLocations.length() == 0) {
            Log.d(TAG, "No pending locations to send")
            return
        }
        
        executor?.execute {
            var connection: HttpURLConnection? = null
            try {
                val url = URL(apiUrl)
                connection = url.openConnection() as HttpURLConnection
                
                connection.requestMethod = "POST"
                connection.setRequestProperty("Content-Type", "application/json")
                connection.setRequestProperty("Authorization", "Bearer $token")
                connection.doOutput = true
                connection.connectTimeout = 30000
                connection.readTimeout = 30000

                // Send locations as array
                val jsonData = pendingLocations.toString()
                
                Log.d(TAG, "Sending ${pendingLocations.length()} locations to server")
                Log.d(TAG, "API Request: $jsonData")

                connection.outputStream.use { outputStream ->
                    outputStream.write(jsonData.toByteArray())
                    outputStream.flush()
                }

                val responseCode = connection.responseCode
                val responseMessage = connection.responseMessage
                
                Log.d(TAG, "API Response: $responseCode - $responseMessage")
                
                handler.post {
                    val timeStr = SimpleDateFormat("HH:mm:ss", Locale.getDefault()).format(Date())
                    
                    // Check for success status codes (200-299 range)
                    if (responseCode in 200..299) {
                        // Success - clear stored locations
                        clearStoredLocations()
                        
                        // Update last API call time
                        locationsPrefs.edit().putLong(KEY_LAST_API_CALL_TIME, System.currentTimeMillis()).apply()
                        
                        updateNotification("Trip tracking - ${pendingLocations.length()} locations synced at $timeStr (Status: $responseCode)")
                        Log.d(TAG, "Batch API call successful - ${pendingLocations.length()} locations sent and cleared (Status: $responseCode)")
                        
                    } else {
                        // Error - keep locations for retry
                        updateNotification("Trip tracking - API error $responseCode at $timeStr (${pendingLocations.length()} locations pending)")
                        Log.e(TAG, "API call failed with code: $responseCode - keeping locations for retry")
                    }
                }

            } catch (e: IOException) {
                Log.e(TAG, "Network error: ${e.message}")
                handler.post {
                    val timeStr = SimpleDateFormat("HH:mm:ss", Locale.getDefault()).format(Date())
                    updateNotification("Trip tracking - Network error at $timeStr (${pendingLocations.length()} locations pending)")
                }
            } catch (e: Exception) {
                Log.e(TAG, "Error sending locations: ${e.message}")
                handler.post {
                    updateNotification("Trip tracking - Error: ${e.message}")
                }
            } finally {
                connection?.disconnect()
            }
        }
    }

    // ======================================
    // LOCATION LISTENER METHODS
    // ======================================

    override fun onLocationChanged(location: Location) {
        val previousLatitude = currentLatitude
        val previousLongitude = currentLongitude
        
        currentLatitude = location.latitude
        currentLongitude = location.longitude
        lastLocationTime = System.currentTimeMillis()
        
        val locationText = String.format("%.6f, %.6f", currentLatitude, currentLongitude)
        val accuracy = String.format("%.1fm", location.accuracy)
        
        // First location set करा
        if (!isFirstLocationSet) {
            firstLocationLatitude = currentLatitude
            firstLocationLongitude = currentLongitude
            isFirstLocationSet = true
            Log.d(TAG, "First location set: $currentLatitude, $currentLongitude")
        }
        
        // Distance calculate करा
        var distanceFromPrevious = 0.0f
        if (previousLatitude != 0.0 && previousLongitude != 0.0) {
            distanceFromPrevious = calculateDistance(previousLatitude, previousLongitude, currentLatitude, currentLongitude)
            totalDistanceTraveled += distanceFromPrevious
        }
        
        val distanceFromFirst = if (isFirstLocationSet) {
            calculateDistance(firstLocationLatitude, firstLocationLongitude, currentLatitude, currentLongitude)
        } else 0.0f
        
        // Store location data locally
        storeLocationData(currentLatitude, currentLongitude)
        
        Log.d(TAG, "Location updated and stored: $locationText, accuracy: $accuracy, distance from first: ${String.format("%.1f", distanceFromFirst)}m")
    }

    private fun calculateDistance(lat1: Double, lon1: Double, lat2: Double, lon2: Double): Float {
        val results = FloatArray(1)
        Location.distanceBetween(lat1, lon1, lat2, lon2, results)
        return results[0]
    }

    // ======================================
    // NOTIFICATION METHODS
    // ======================================

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val serviceChannel = NotificationChannel(
                CHANNEL_ID,
                "Trip Location Tracking",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Background trip location tracking service"
                setSound(null, null)
                enableVibration(false)
                setShowBadge(false)
            }

            val manager = getSystemService(NotificationManager::class.java)
            manager?.createNotificationChannel(serviceChannel)
        }
    }

    private fun createNotification(content: String): Notification {
        val notificationIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        }
        
        val pendingIntent = PendingIntent.getActivity(
            this, 0, notificationIntent,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            } else {
                PendingIntent.FLAG_UPDATE_CURRENT
            }
        )

        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Trip Tracking Active")
            .setContentText(content)
            .setSmallIcon(android.R.drawable.ic_menu_mylocation)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setSilent(true)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setForegroundServiceBehavior(NotificationCompat.FOREGROUND_SERVICE_IMMEDIATE)
            .build()
    }

    private fun updateNotification(content: String) {
        try {
            val notification = createNotification(content)
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            notificationManager.notify(NOTIFICATION_ID, notification)
        } catch (e: Exception) {
            Log.e(TAG, "Error updating notification: ${e.message}")
        }
    }

    // ======================================
    // SERVICE LIFECYCLE METHODS
    // ======================================

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        Log.d(TAG, "Service onDestroy called")
        super.onDestroy()
        isServiceRunning = false
        
        try {
            locationManager.removeUpdates(this)
        } catch (e: SecurityException) {
            Log.e(TAG, "Error in onDestroy: ${e.message}")
        }
        
        stopPeriodicTasks()
        
        wakeLock?.let {
            if (it.isHeld) {
                it.release()
            }
        }
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        Log.d(TAG, "onTaskRemoved called - app was killed")
        super.onTaskRemoved(rootIntent)
        
        // Service restart करण्यासाठी
        val restartServiceIntent = Intent(applicationContext, this.javaClass)
        restartServiceIntent.setPackage(packageName)
        startService(restartServiceIntent)
    }

    // LocationListener methods
    override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {
        Log.d(TAG, "Location provider status changed: $provider, status: $status")
    }
    
    override fun onProviderEnabled(provider: String) {
        Log.d(TAG, "Location provider enabled: $provider")
    }
    
    override fun onProviderDisabled(provider: String) {
        Log.d(TAG, "Location provider disabled: $provider")
    }
}