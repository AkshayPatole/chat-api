package com.example.baap_crm_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class BootReceiver : BroadcastReceiver() {
    
    companion object {
        private const val TAG = "BootReceiver"
        private const val PREFS_NAME = "TripServicePrefs"
    }
    
    override fun onReceive(context: Context, intent: Intent) {
        Log.d(TAG, "Boot receiver called with action: ${intent.action}")
        
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_PACKAGE_REPLACED -> {
                
                // Check if trip was active before reboot
                val sharedPrefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                val isActive = sharedPrefs.getBoolean("isActive", false)
                val tripId = sharedPrefs.getString("tripId", "") ?: ""
                
                Log.d(TAG, "Checking trip status - isActive: $isActive, tripId: $tripId")
                
                if (isActive && tripId.isNotEmpty()) {
                    Log.d(TAG, "Restarting trip service after boot")
                    
                    // Service restart करा
                    val serviceIntent = Intent(context, TripLocationService::class.java)
                    
                    try {
                        context.startForegroundService(serviceIntent)
                        Log.d(TAG, "Trip service restarted successfully")
                    } catch (e: Exception) {
                        Log.e(TAG, "Failed to restart trip service: ${e.message}")
                    }
                } else {
                    Log.d(TAG, "No active trip found, service not restarted")
                }
            }
        }
    }
}