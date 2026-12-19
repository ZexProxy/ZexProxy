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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const channel = MethodChannel(
    'com.example.zex_proxy/vpn',
  );

  String status = 'VPN DISCONNECTED';
  bool loading = false;
  bool permissionGranted = false;

  Future<void> connectVpn() async {
    setState(() {
      loading = true;
    });

    try {
      final bool? granted =
          await channel.invokeMethod<bool>('prepareVpn');

      if (!mounted) return;

      setState(() {
        permissionGranted = granted == true;
        status = permissionGranted
            ? 'PERMISSION GRANTED - VPN NOT CONNECTED'
            : 'VPN PERMISSION NOT GRANTED';
      });
    } on PlatformException catch (e) {
      if (!mounted) return;

      setState(() {
        status = 'ERROR: ${e.message ?? "Unknown error"}';
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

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
              onPressed: loading ? null : connectVpn,
              child: Text(
                loading ? 'PLEASE WAIT...' : 'CONNECT',
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
