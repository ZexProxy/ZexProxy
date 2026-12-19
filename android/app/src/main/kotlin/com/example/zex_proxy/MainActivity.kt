package com.example.zex_proxy

import android.content.Intent
import android.net.VpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

private val CHANNEL = "com.example.zex_proxy/vpn"

override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)

    MethodChannel(
        flutterEngine.dartExecutor.binaryMessenger,
        CHANNEL
    ).setMethodCallHandler { call, result ->

        when (call.method) {
            "prepareVpn" -> {
                val intent = VpnService.prepare(this)

                if (intent == null) {
                    result.success(true)
                } else {
                    startActivityForResult(intent, 100)
                    result.success(false)
                }
            }

            else -> result.notImplemented()
        }
    }
}

}
