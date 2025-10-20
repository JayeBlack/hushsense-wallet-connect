package com.hushsense.hedera_wallet_connect

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * Activity to handle deep link returns from wallet apps
 * This is used when the wallet app redirects back to Hushsense after
 * approving or rejecting a connection/transaction
 */
class DeepLinkActivity : Activity() {
    
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Get the deep link data
        val data = intent?.data
        
        if (data != null) {
            // Log the deep link for debugging
            android.util.Log.d("DeepLinkActivity", "Received deep link: $data")
            
            // Extract WalletConnect callback data
            val uri = data.toString()
            
            // Broadcast the deep link to the app
            val broadcastIntent = Intent("com.hushsense.WALLET_CALLBACK").apply {
                putExtra("uri", uri)
                putExtra("scheme", data.scheme)
                putExtra("host", data.host)
                putExtra("path", data.path)
            }
            sendBroadcast(broadcastIntent)
            
            // Return to the main app
            val packageManager = packageManager
            val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
            
            if (launchIntent != null) {
                launchIntent.addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or 
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                )
                startActivity(launchIntent)
            }
        }
        
        // Close this activity
        finish()
    }
}