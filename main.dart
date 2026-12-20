import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
void main() => runApp(const ZexProxyApp());

const navy = Color(0xFFFFFFFF);
const pageBg = Color(0xFF090909);
const blue = Color(0xFFE50914);
const purple = Color(0xFF790000);
const teal = Color(0xFF00C853);

class ZexProxyApp extends StatelessWidget {
  const ZexProxyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ZEX PROXY',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: pageBg,
        colorScheme: ColorScheme.fromSeed(seedColor: blue),
        fontFamily: 'Roboto',
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  bool connected = false;
static const vpnChannel = MethodChannel('com.example.zex_proxy/vpn');

Future<void> connectVpn() async {
  if (!Platform.isAndroid) return;

  try {
    final bool? granted = await vpnChannel.invokeMethod<bool>('prepareVpn');

    if (granted == true && mounted) {
      setState(() => connected = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Izin VPN diberikan. Tunnel belum aktif.')),
      );
    }
  } on PlatformException catch (e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal meminta izin VPN: ${e.message}')),
    );
  }
}
  final pages = const [
    HomePage(),
    SearchIpPage(),
    CheckIpPage(),
    BrowserPage(),
    AccountPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final titles = ['Home', 'Cari IP', 'Cek IP', 'Browser', 'Akun'];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        titleSpacing: 18,
        title: Row(children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              gradient: const LinearGradient(colors: [blue, purple]),
            ),
            child: const Center(
              child: Text('Z', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
            ),
          ),
          const SizedBox(width: 12),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ZEX PROXY', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
            Text('Powered by Flutter', style: TextStyle(fontSize: 12, color: Colors.blueGrey)),
          ]),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(color: const Color(0xFFF1F3F8), borderRadius: BorderRadius.circular(20)),
            child: Text(connected ? '● ON' : '○ OFF',
              style: TextStyle(fontWeight: FontWeight.bold, color: connected ? teal : Colors.blueGrey)),
          ),
        ]),
      ),
      body: IndexedStack(
        index: index,
        children: [
          HomePage(
            connected: connected,
            onToggle: () => setState(() => connected = !connected),
            onNavigate: (i) => setState(() => index = i),
          ),
          const SearchIpPage(),
          const CheckIpPage(),
          const BrowserPage(),
          const AccountPage(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => setState(() => index = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFE5E9FF),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.gps_fixed_rounded), label: 'Cari IP'),
          NavigationDestination(icon: Icon(Icons.search_rounded), label: 'Cek IP'),
          NavigationDestination(icon: Icon(Icons.language_rounded), label: 'Browser'),
          NavigationDestination(icon: Icon(Icons.person_rounded), label: 'Akun'),
        ],
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  final bool connected;
  final VoidCallback? onToggle;
  final ValueChanged<int>? onNavigate;
  const HomePage({super.key, this.connected = false, this.onToggle, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(18), children: [
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: const LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A1A), Color(0xFF790000)],
          ),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('STATUS KONEKSI', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const Spacer(),
            _pill(connected ? 'TERHUBUNG' : 'TERPUTUS'),
          ]),
          const SizedBox(height: 24),
          Text(connected ? 'Koneksi aktif' : 'Belum terhubung',
            style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          Text(connected ? 'Mode demo aktif. Belum memakai tunnel VPN.' : 'Pilih server milikmu, lalu hubungkan.',
            style: const TextStyle(color: Colors.white70, fontSize: 14)),
          const SizedBox(height: 24),
          InkWell(
            borderRadius: BorderRadius.circular(40),
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 18),
              decoration: BoxDecoration(color: Colors.black.withOpacity(.18), borderRadius: BorderRadius.circular(40)),
              child: Row(children: [
                const CircleAvatar(backgroundColor: Colors.white, child: Icon(Icons.bolt, color: Color(0xFFFFC83D), size: 30)),
                const SizedBox(width: 18),
                Expanded(child: Column(children: [
                  Text(connected ? 'DEMO ON' : 'OFF', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                  Text(connected ? 'Ketuk untuk mematikan demo' : 'Ketuk untuk simulasi koneksi', style: const TextStyle(color: Colors.white70)),
                ])),
              ]),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: const [
        Expanded(child: MetricCard(label: '↓ Download', value: '0.0 KB/s', color: teal)),
        SizedBox(width: 10),
        Expanded(child: MetricCard(label: '↑ Upload', value: '0.0 KB/s', color: blue)),
        SizedBox(width: 10),
        Expanded(child: MetricCard(label: '◷ Latency', value: '-- ms', color: Color(0xFFB66A13))),
      ]),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: ActionTile(icon: Icons.science_outlined, label: 'Tes koneksi', onTap: () => _notice(context, 'Tes koneksi akan dihubungkan ke server milikmu pada tahap berikutnya.'))),
        const SizedBox(width: 10),
        Expanded(child: ActionTile(icon: Icons.refresh_rounded, label: 'Segarkan port', onTap: () => _notice(context, 'Belum ada server yang dikonfigurasi.'))),
        const SizedBox(width: 10),
        Expanded(child: ActionTile(icon: Icons.gps_fixed, label: 'Cari IP', onTap: () => onNavigate?.call(1))),
      ]),
      const SizedBox(height: 18),
      const InfoCard(title: 'Catatan', text: 'Ini adalah tahap pertama: antarmuka dan navigasi sudah dibuat. Tombol koneksi saat ini hanya simulasi, bukan VPN/proxy sungguhan.'),
    ]);
  }
}

class SearchIpPage extends StatefulWidget {
  const SearchIpPage({super.key});

  @override
  State<SearchIpPage> createState() => _SearchIpPageState();
}

class _SearchIpPageState extends State<SearchIpPage> {
  final controller = TextEditingController();

  String mode = 'Ultimate Auto';
  int count = 5;
  bool searched = false;
  bool loading = false;

  String resultIp = '';
  String resultCountry = '';
  String resultCity = '';
  String resultIsp = '';
  String resultAsn = '';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> searchIP() async {
    final ip = controller.text.trim();

    if (InternetAddress.tryParse(ip) == null) {
      _notice(context, 'Format IP tidak valid.');
      return;
    }

    setState(() => loading = true);

    try {
      final response = await http
          .get(Uri.parse('https://ipwho.is/$ip'))
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final connection = data['connection'] ?? {};

        setState(() {
          resultIp = data['ip']?.toString() ?? '-';
          resultCountry = data['country']?.toString() ?? '-';
          resultCity = data['city']?.toString() ?? '-';
          resultIsp = connection['isp']?.toString() ?? '-';
          resultAsn = connection['asn']?.toString() ?? '-';
          searched = true;
        });
      } else {
        _notice(context, 'IP tidak ditemukan.');
      }
    } catch (e) {
      _notice(context, 'Gagal mengambil data. Periksa internet.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Cari IP',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: navy,
          ),
        ),
        const SizedBox(height: 5),
        const Text('Masukkan IP untuk melihat informasi jaringan yang tersedia.'),
        const SizedBox(height: 18),

        TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            hintText: 'Contoh: 1.1.1.1',
            prefixIcon: const Icon(Icons.gps_fixed),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
          ),
        ),

        const SizedBox(height: 18),
        const Text(
          'PILIH MODE',
          style: TextStyle(fontWeight: FontWeight.w800, color: navy),
        ),
        const SizedBox(height: 8),

        ...[
          'Ultimate Auto',
          'Full Scan',
          'City Only',
          'ISP / ASN Only',
          'Country Only',
          'Custom Mode'
        ].map((m) => RadioListTile<String>(
              value: m,
              groupValue: mode,
              onChanged: (v) => setState(() => mode = v!),
              title: Text(m),
              subtitle: Text(_modeDescription(m)),
              activeColor: blue,
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            )),

        const SizedBox(height: 14),
        const Text(
          'JUMLAH HASIL',
          style: TextStyle(fontWeight: FontWeight.w800, color: navy),
        ),

        Slider(
          value: count.toDouble(),
          min: 1,
          max: 15,
          divisions: 14,
          label: '$count',
          onChanged: (v) => setState(() => count = v.round()),
        ),

        Text('$count hasil'),

        const SizedBox(height: 14),

        GradientButton(
          text: loading ? 'MENCARI...' : '🚀 MULAI PENCARIAN',
          onPressed: loading ? () {} : searchIP,
        ),

        if (searched) ...[
          const SizedBox(height: 16),
          InfoCard(title: 'IP ADDRESS', text: resultIp),
          InfoCard(title: 'COUNTRY', text: resultCountry),
          InfoCard(title: 'CITY', text: resultCity),
          InfoCard(title: 'ISP / PROVIDER', text: resultIsp),
          InfoCard(title: 'ASN', text: resultAsn),
        ],
      ],
    );
  }
}
String _modeDescription(String m) {
  switch (m) {
    case 'Full Scan': return 'Mode detail untuk data lookup yang tersedia.';
    case 'City Only': return 'Fokus pada informasi kota.';
    case 'ISP / ASN Only': return 'Fokus pada provider dan ASN.';
    case 'Country Only': return 'Fokus pada informasi negara.';
    case 'Custom Mode': return 'Pengaturan filter secara manual.';
    default: return 'Mode otomatis untuk lookup informasi IP.';
  }
}

class CheckIpPage extends StatelessWidget {
  const CheckIpPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Cek IP', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 6),
    const Text('Lihat alamat IP publik dan informasi jaringan perangkat.'),
    const SizedBox(height: 18),
    const InfoCard(title: 'Alamat IP', text: 'Belum dimuat — sambungkan layanan IP lookup pada tahap integrasi API.'),
    const InfoCard(title: 'Lokasi', text: 'Negara dan kota akan ditampilkan setelah API dikonfigurasi.'),
    const InfoCard(title: 'Provider / ASN', text: 'Informasi ISP dan ASN akan ditampilkan jika disediakan oleh layanan lookup.'),
    GradientButton(text: 'PERIKSA IP SAYA', onPressed: () => _notice(context, 'Fitur cek IP memerlukan koneksi API.')),
  ]);
}

class BrowserPage extends StatelessWidget {
  const BrowserPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('Browser', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: navy)),
    const SizedBox(height: 6),
    const Text('Browser sederhana akan ditambahkan pada tahap berikutnya.'),
    const SizedBox(height: 18),
    const InfoCard(title: 'Privasi', text: 'Jangan masukkan kata sandi atau data sensitif ke halaman yang tidak kamu percayai.'),
  ]);
}

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
  borderRadius: BorderRadius.circular(26),
  gradient: const LinearGradient(
    colors: [Color(0xFF1A1A1A), Color(0xFF790000)],
  ),
),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PROFIL PELANGGAN', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1)),
        SizedBox(height: 18),
        Text('Pengguna', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
        SizedBox(height: 14),
        Text('Masa aktif: Belum berlangganan', style: TextStyle(color: Colors.white)),
        Text('Pemakaian kuota: 0 MB', style: TextStyle(color: Colors.white)),
      ]),
    ),
    const SizedBox(height: 16),
    const InfoCard(title: 'Akun', text: 'Login, langganan, pembayaran, dan referral akan dihubungkan ke backend pada tahap berikutnya.'),
  ]);
}

class MetricCard extends StatelessWidget {
  final String label, value; final Color color;
  const MetricCard({super.key, required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 8),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Column(children: [
      Text(label, style: const TextStyle(color: Colors.blueGrey, fontSize: 11)),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13)),
    ]),
  );
}

class ActionTile extends StatelessWidget {
  final IconData icon; final String label; final VoidCallback onTap;
  const ActionTile({super.key, required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Expanded(child: InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(18),
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Column(children: [
        Icon(icon, color: blue, size: 27),
        const SizedBox(height: 9),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      ]),
    ),
  ));
}

class InfoCard extends StatelessWidget {
  final String title, text;
  const InfoCard({super.key, required this.title, required this.text});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(17),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: navy)),
      const SizedBox(height: 6),
      Text(text, style: const TextStyle(color: Colors.blueGrey, height: 1.35)),
    ]),
  );
}

class GradientButton extends StatelessWidget {
  final String text; final VoidCallback onPressed;
  const GradientButton({super.key, required this.text, required this.onPressed});
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), gradient: const LinearGradient(colors: [blue, purple])),
    child: ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
        foregroundColor: Colors.white, minimumSize: const Size.fromHeight(58),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w900)),
    ),
  );
}

Widget _pill(String text) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  decoration: BoxDecoration(color: Colors.white.withOpacity(.18), borderRadius: BorderRadius.circular(20)),
  child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
);

void _notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
