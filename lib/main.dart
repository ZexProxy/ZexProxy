import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const ZexProxyApp());
}

const red = Color(0xFFE50914);
const bg = Color(0xFF090909);
const card = Color(0xFF191919);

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
    @override
  void initState() {
    super.initState();
    fetchIP();
  }
  int selectedIndex = 0;
  int selectedServer = 0;
  int selectedMode = 0;
  final TextEditingController ipController =
    TextEditingController();

String searchedIP = '';
String searchedCountry = '';
bool isSearchingIP = false;

final modes = [
  'AUTO',
  'HTTP',
  'HTTPS / SSL',
  'SSH',
  'UDP',
  'GAME',
  'BROWSING',
  'ALL REGION',
];

  bool connected = false;
  String publicIP = 'Loading...';
String country = 'Loading...';

  final servers = [
  ['🌍', 'All Region'],
  ['🇮🇩', 'Indonesia'],
  ['🇸🇬', 'Singapore'],
  ['🇯🇵', 'Japan'],
  ['🇵🇭', 'Philippines'],
  ['🇰🇭', 'Cambodia'],
  ['🇲🇲', 'Myanmar'],
  ['🇺🇸', 'United States'],
  ['🇬🇧', 'United Kingdom'],
  ['🇩🇪', 'Germany'],
  ['🇳🇱', 'Netherlands'],
  ['🇫🇷', 'France'],
  ['🇰🇷', 'South Korea'],
  ['🇹🇭', 'Thailand'],
  ['🇲🇾', 'Malaysia'],
];
    Future<void> fetchIP() async {
try {
final response = await http
.get(Uri.parse('https://ipwho.is/'))
.timeout(const Duration(seconds: 15));

if (!mounted) return;

final data = jsonDecode(response.body);

if (response.statusCode == 200 && data['success'] == true) {
  setState(() {
    publicIP = data['ip'] ?? 'Unknown';
    country = data['country'] ?? 'Unknown';
  });
} else {
  setState(() {
    publicIP = 'Unavailable';
    country = 'Unavailable';
  });
}

} catch (e) {
if (!mounted) return;

setState(() {
  publicIP = 'Connection failed';
  country = 'Connection failed';
});

}
    }
  Future<void> searchIP() async {
  final ip = ipController.text.trim();

  if (ip.isEmpty) return;

  setState(() {
    isSearchingIP = true;
    searchedCountry = 'Searching...';
  });

  try {
    final response = await http
        .get(Uri.parse('https://ipwho.is/$ip'))
        .timeout(const Duration(seconds: 15));

    final data = jsonDecode(response.body);

    if (!mounted) return;

    setState(() {
      if (response.statusCode == 200 &&
          data['success'] == true) {
        searchedIP = data['ip'] ?? ip;
        searchedCountry = data['country'] ?? 'Unknown';
      } else {
        searchedIP = ip;
        searchedCountry = 'IP not found';
      }
      isSearchingIP = false;
    });
  } catch (e) {
    if (!mounted) return;

    setState(() {
      searchedCountry = 'Connection failed';
      isSearchingIP = false;
    });
  }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        title: const Text(
          'ZEX PROXY',
          style: TextStyle(
            color: red,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
        centerTitle: true,
      ),
      body: selectedIndex == 0
          ? homeScreen()
          : selectedIndex == 1
              ? ipScreen()
              : accountScreen(),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: card,
        selectedItemColor: red,
        unselectedItemColor: Colors.white54,
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.language),
            label: 'IP Check',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  Widget homeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const Icon(
            Icons.shield,
            color: red,
            size: 85,
          ),
          const Text(
            'ZEX PROXY',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'YOUR PRIVACY, OUR PRIORITY',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 11,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 30),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: red.withOpacity(0.5)),
            ),
            child: Column(
              children: [
                Text(
                  connected ? 'CONNECTED' : 'DISCONNECTED',
                  style: TextStyle(
                    color: connected ? Colors.green : red,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'VPN server belum dikonfigurasi.',
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 125,
                    height: 125,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: red,
                      boxShadow: [
                        BoxShadow(
                          color: red.withOpacity(0.35),
                          blurRadius: 25,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.power_settings_new,
                      size: 65,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'VPN SERVER NOT CONFIGURED',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          
          sectionTitle('SELECT MODE'),

          const SizedBox(height: 12),

          Wrap(
           spacing: 8,
           runSpacing: 8,
           children: List.generate(modes.length, (index) {
            final selected = selectedMode == index;

            return ChoiceChip(
             label: Text(modes[index]),
             selected: selected,
             selectedColor: red,
             backgroundColor: card,
             labelStyle: TextStyle(
              color: selected ? Colors.white : 
           Colors.white70,
               fontWeight: FontWeight.bold,
             ),
             onSelected: (value) {
              setState(() {
               selectedMode = index;
              });
             },
            );
           }),
          ),

          const SizedBox(height: 25),
          sectionTitle('SELECT SERVER'),

          const SizedBox(height: 12),

          ...List.generate(servers.length, (index) {
            return serverTile(index);
          }),

          const SizedBox(height: 20),

          sectionTitle('CONNECTION INFORMATION'),

          const SizedBox(height: 12),

          infoCard('IP ADDRESS', publicIP),
          infoCard('COUNTRY', country),
          infoCard('PING', '-- ms'),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget serverTile(int index) {
    final selected = selectedServer == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedServer = index;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF301010) : card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? red : Colors.white12,
          ),
        ),
        child: Row(
          children: [
            Text(
              servers[index][0],
              style: const TextStyle(fontSize: 27),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                servers[index][1],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected ? red : Colors.white54,
            ),
          ],
        ),
      ),
    );
  }

  Widget sectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
          color: red,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    );
  }

  Widget infoCard(String title, String value) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(color: Colors.white54),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

 Widget ipScreen() {
return Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(Icons.language, color: red, size: 70),
const SizedBox(height: 20),
const Text(
'IP CHECK',
style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
),
const SizedBox(height: 20),
Text('IP Address: $publicIP'),
const SizedBox(height: 10),
Text('Country: $country'),
const SizedBox(height: 20),
ElevatedButton(
onPressed: fetchIP,
child: const Text('REFRESH IP'),
),
],
),
);
}

Widget accountScreen() {
return Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Icon(
Icons.account_circle,
size: 80,
color: red,
),
const SizedBox(height: 15),
const Text(
'GUEST USER',
style: TextStyle(
fontSize: 22,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 10),
const Text(
'Welcome to ZEX PROXY',
style: TextStyle(color: Colors.white54),
),
],
),
);
}
}
