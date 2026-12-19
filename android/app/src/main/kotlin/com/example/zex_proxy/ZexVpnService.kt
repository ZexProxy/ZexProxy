package com.example.zex_proxy

import android.net.VpnService
import android.content.Intent
import android.os.ParcelFileDescriptor
import android.util.Log

class ZexVpnService : VpnService() {

    private var vpnInterface: ParcelFileDescriptor? = null

    override fun onStartCommand(
        intent: Intent?,
        flags: Int,
        startId: Int
    ): Int {
        Log.d("ZEX_PROXY", "VPN service started")
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        vpnInterface?.close()
        vpnInterface = null

        Log.d("ZEX_PROXY", "VPN service stopped")
        super.onDestroy()
    }
}
