import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const ZexProxyApp());
}

class ZexProxyApp extends StatelessWidget {
  const ZexProxyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZEX PROXY',
      theme: ThemeData.dark(),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090909),
      appBar: AppBar(
        backgroundColor: const Color(0xFF790000),
        title: const Text(
          'ZEX PROXY',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shield,
              color: Color(0xFFE50914),
              size: 90,
            ),
            const SizedBox(height: 20),
            const Text(
              'ZEX PROXY RED EDITION',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 35),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE50914),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 55,
                  vertical: 18,
                ),
              ),
              onPressed: () async {
  const channel = MethodChannel('com.example.zex_proxy/vpn');

  try {
    final bool? granted =
        await channel.invokeMethod<bool>('prepareVpn');

    if (granted == true) {
      debugPrint('Izin VPN diberikan. Tunnel belum aktif.');
    }
  } on PlatformException catch (e) {
    debugPrint('Gagal meminta izin VPN: ${e.message}');
  }
},
              child: const Text('CONNECT'),
            ),
            const SizedBox(height: 15),
            const Text(
              'VPN DISCONNECTED',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
