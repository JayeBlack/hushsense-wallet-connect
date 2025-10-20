package com.hushsense.hedera_wallet_connect

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** HederaWalletConnectPlugin */
class HederaWalletConnectPlugin: FlutterPlugin, MethodCallHandler {
    private lateinit var channel : MethodChannel
    private lateinit var context: Context

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "hedera_wallet_connect")
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "isAppInstalled" -> {
                val packageName = call.argument<String>("packageName")
                if (packageName != null) {
                    result.success(isAppInstalled(packageName))
                } else {
                    result.error("INVALID_ARGS", "Package name cannot be null.", null)
                }
            }
            "openWallet" -> {
                val packageName = call.argument<String>("packageName")
                val deepLink = call.argument<String>("deepLink")
                val uri = call.argument<String>("uri")
                if (packageName != null && deepLink != null && uri != null) {
                    openWallet(packageName, deepLink, uri, result)
                } else {
                    result.error("INVALID_ARGS", "Missing arguments for openWallet.", null)
                }
            }
            else -> result.notImplemented()
        }
    }

    private fun isAppInstalled(packageName: String): Boolean {
        return try {
            context.packageManager.getPackageInfo(packageName, 0)
            true
        } catch (e: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun openWallet(packageName: String, deepLink: String, uri: String, result: Result) {
        if (!isAppInstalled(packageName)) {
            // If the app is not installed, open the Play Store.
            val playStoreUrl = "https://play.google.com/store/apps/details?id=$packageName"
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse(playStoreUrl)).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
            // Report back to Flutter that we opened the Play Store, not the wallet.
            result.success(false) 
            return
        }

        try {
            // App is installed, try opening the deep link.
            val fullDeepLink = Uri.parse("$deepLink?uri=$uri")
            val intent = Intent(Intent.ACTION_VIEW, fullDeepLink).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error("OPEN_FAILED", "Failed to open wallet app.", e.toString())
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
