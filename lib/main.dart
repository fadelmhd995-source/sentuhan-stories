
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'firebase_options.dart';
import 'providers/cart_provider.dart';
import 'screens/cart_page.dart';
import 'screens/history_page.dart';
import 'screens/profile_page.dart';

const Color primaryRed = Color(0xFF801D24);
const Color darkRed = Color(0xFF581419);
const Color cream = Color(0xFFF7F3F0);
const Color silver = Color(0xFFC0C0C0);

const String brandName = 'SENTUHAN.STORIES';
const String whatsappNumber = '6281539910540';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => CartProvider(),
      child: const SentuhanStoriesApp(),
    ),
  );
}

// ==========================================
// APLIKASI UTAMA
// ==========================================

class SentuhanStoriesApp extends StatelessWidget {
  const SentuhanStoriesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: brandName,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryRed,
          surface: const Color(0xFFFCFAF8),
        ),
        scaffoldBackgroundColor: const Color(0xFFFCFAF8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFCFAF8),
          foregroundColor: Color(0xFF292322),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: Color(0xFF292322),
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -.2,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: Color(0xFFECE5E1)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
          labelStyle: const TextStyle(color: Color(0xFF766D69), fontSize: 13),
          hintStyle: const TextStyle(color: Color(0xFFAAA19D), fontSize: 13),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE6DEDA)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE6DEDA)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: primaryRed, width: 1.4),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryRed,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
            textStyle: const TextStyle(fontWeight: FontWeight.w600, letterSpacing: .2),
          ),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

// ==========================================
// AUTH GATE
// ==========================================

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: primaryRed,
              ),
            ),
          );
        }

        if (snapshot.hasData) {
          return const HomePage();
        }

        return const LoginPage();
      },
    );
  }
}

// ==========================================
// LOGIN DAN REGISTER
// ==========================================

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true;
  bool isLoading = false;
  bool showPassword = false;

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> submitAuth() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showMessage('Email dan password wajib diisi.');
      return;
    }

    if (password.length < 6) {
      showMessage('Password minimal 6 karakter.');
      return;
    }

    setState(() => isLoading = true);

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Email atau password salah.';
          break;
        case 'email-already-in-use':
          message = 'Email sudah digunakan.';
          break;
        case 'weak-password':
          message = 'Password terlalu lemah.';
          break;
        case 'invalid-email':
          message = 'Format email tidak valid.';
          break;
        case 'network-request-failed':
          message = 'Periksa koneksi internet.';
          break;
        default:
          message = e.message ?? 'Terjadi kesalahan.';
      }

      showMessage(message);
    } catch (_) {
      showMessage('Terjadi kesalahan. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Image.asset(
                'assets/images/sentuhan_stories_logo.png',
                height: 120,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.favorite,
                  color: primaryRed,
                  size: 85,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                brandName,
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: primaryRed,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sentuhan rasa melalui stories',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 30),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isLogin ? 'Selamat Datang!' : 'Buat Akun Baru',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: primaryRed,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isLogin
                          ? 'Login untuk melanjutkan.'
                          : 'Daftarkan akun kamu.',
                      style: const TextStyle(color: Colors.black54),
                    ),
                    const SizedBox(height: 24),
                    const Text('Email'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Masukkan email',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text('Password'),
                    const SizedBox(height: 8),
                    TextField(
                      controller: passwordController,
                      obscureText: !showPassword,
                      decoration: InputDecoration(
                        hintText: 'Masukkan password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              showPassword = !showPassword;
                            });
                          },
                          icon: Icon(
                            showPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : submitAuth,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryRed,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(isLogin ? 'LOGIN' : 'DAFTAR'),
                      ),
                    ),
                    Center(
                      child: TextButton(
                        onPressed: isLoading
                            ? null
                            : () {
                                setState(() {
                                  isLogin = !isLogin;
                                });
                              },
                        child: Text(
                          isLogin
                              ? 'Belum punya akun? Daftar di sini'
                              : 'Sudah punya akun? Login di sini',
                          style: const TextStyle(color: primaryRed),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// MODEL PAKET LAYANAN
// ==========================================

class ServicePackage {
  final String name;
  final String category;
  final String description;
  final int price;
  final List<String> features;
  final IconData icon;

  const ServicePackage({
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.features,
    required this.icon,
  });
}

const List<ServicePackage> servicePackages = [
  ServicePackage(
    name: 'Package 1',
    category: 'Wedding',
    description: 'Engagement / Prewedding (1 Hari)',
    price: 450000,
    features: [
      'Engagement / Prewedding (1 Hari)',
      'Instagram Story 3–4 up (kombinasi edit dan non-edit)',
      '1 video trend TikTok (by request)',
      '1 video recap full',
      'Unlimited moment video',
    ],
    icon: Icons.favorite,
  ),
  ServicePackage(
    name: 'Package 2',
    category: 'Wedding',
    description: 'Akad & Resepsi (1 Hari)',
    price: 550000,
    features: [
      'Akad & Resepsi (1 Hari)',
      'Instagram Story 5–6 up (kombinasi edit dan non-edit)',
      '1 video trend TikTok (by request)',
      '1 video recap full',
      'Unlimited moment video',
    ],
    icon: Icons.favorite,
  ),
  ServicePackage(
    name: 'Package 3',
    category: 'Wedding',
    description: 'Akad & Resepsi (Beda Hari)',
    price: 650000,
    features: [
      'Akad & Resepsi (Beda Hari)',
      'Instagram Story 6–7 up',
      '2 video trend TikTok (by request)',
      '1 video recap full',
      'Unlimited moment video',
    ],
    icon: Icons.camera_alt,
  ),
];

// ==========================================
// FORMAT RUPIAH
// ==========================================

String formatRupiah(int number) {
  final value = number.toString();
  final result = StringBuffer();

  for (int i = 0; i < value.length; i++) {
    result.write(value[i]);

    final remaining = value.length - i - 1;

    if (remaining > 0 && remaining % 3 == 0) {
      result.write('.');
    }
  }

  return 'Rp$result';
}

// ==========================================
// BERANDA - EDITORIAL MINIMAL
// ==========================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  Future<void> openWhatsApp({String? message}) async {
    final text = Uri.encodeComponent(message ??
        'Halo SENTUHAN.STORIES, saya ingin bertanya tentang layanan dokumentasi.');
    final uri = Uri.parse('https://wa.me/$whatsappNumber?text=$text');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka WhatsApp.')),
      );
    }
  }

  Future<void> logout() async => FirebaseAuth.instance.signOut();

  void _openTab(int index) {
    setState(() => selectedIndex = index);
    if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage()));
    } else if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryPage()));
    } else if (index == 3) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfilePage()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF8),
      appBar: AppBar(
        titleSpacing: 22,
        title: Row(children: [
          Image.asset('assets/images/sentuhan_stories_logo.png', height: 32, width: 32,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Icon(Icons.camera_alt_outlined, color: primaryRed)),
          const SizedBox(width: 9),
          const Text('SENTUHAN.STORIES', style: TextStyle(fontSize: 14, letterSpacing: 1.05, fontWeight: FontWeight.w700)),
        ]),
        actions: [
          IconButton(tooltip: 'Keluar', onPressed: logout,
              icon: const Icon(Icons.logout_rounded, size: 20)),
          const SizedBox(width: 8),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 30),
            sliver: SliverList(delegate: SliverChildListDelegate([
              const Text('JAMBI  /  WEDDING & EVENT CONTENT',
                style: TextStyle(fontSize: 10, letterSpacing: 1.65, color: Color(0xFF8D7771), fontWeight: FontWeight.w600)),
              const SizedBox(height: 13),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 25, 22, 23),
                decoration: BoxDecoration(
                  color: const Color(0xFF641A20),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('YOUR DAY,\nYOUR STORY.',
                    style: TextStyle(color: Colors.white, fontSize: 31, height: 1.12,
                      fontWeight: FontWeight.w300, letterSpacing: .3)),
                  const SizedBox(height: 14),
                  Container(width: 34, height: 1, color: const Color(0xFFD9B8A8)),
                  const SizedBox(height: 13),
                  const Text('Momen yang berarti, diceritakan dengan cara yang personal.',
                    style: TextStyle(color: Color(0xFFE9DAD5), fontSize: 13, height: 1.55)),
                  const SizedBox(height: 22),
                  OutlinedButton(
                    onPressed: () => _openTab(1),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFFD9B8A8)),
                      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
                      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
                    ),
                    child: const Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('MULAI BOOKING', style: TextStyle(fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
                      SizedBox(width: 14), Icon(Icons.arrow_forward, size: 15),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 31),
              const _SectionHeading(kicker: 'WHAT WE DO', title: 'Cerita di setiap momen.'),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _EditorialCategory(number: '01', title: 'Wedding', subtitle: 'Hari istimewa', onTap: () {})),
                const SizedBox(width: 9),
                Expanded(child: _EditorialCategory(number: '02', title: 'Birthday', subtitle: 'Perayaan', onTap: () => openWhatsApp(message: 'Halo, saya ingin bertanya layanan Birthday.'))),
              ]),
              const SizedBox(height: 9),
              Row(children: [
                Expanded(child: _EditorialCategory(number: '03', title: 'Graduation', subtitle: 'Pencapaian', onTap: () => openWhatsApp(message: 'Halo, saya ingin bertanya layanan Graduation.'))),
                const SizedBox(width: 9),
                Expanded(child: _EditorialCategory(number: '04', title: 'All Event', subtitle: 'Cerita lainnya', onTap: () => openWhatsApp(message: 'Halo, saya ingin bertanya layanan All Event.'))),
              ]),
              const SizedBox(height: 32),
              const _SectionHeading(kicker: 'SELECTED SERVICES', title: 'Paket dokumentasi'),
              const SizedBox(height: 6),
              const Text('Pilih pendamping cerita untuk hari spesialmu.',
                style: TextStyle(color: Color(0xFF827873), fontSize: 12)),
              const SizedBox(height: 15),
              ...servicePackages.map((service) => ServiceCard(service: service)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(color: const Color(0xFFF1EAE6), borderRadius: BorderRadius.circular(4)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('LET’S MAKE IT MEMORABLE', style: TextStyle(fontSize: 10, letterSpacing: 1.4, color: primaryRed, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('Ada acara yang ingin kamu abadikan?', style: TextStyle(fontSize: 18, color: Color(0xFF332B28), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 7),
                  const Text('Diskusikan kebutuhan dokumentasimu bersama tim kami.', style: TextStyle(fontSize: 12, color: Color(0xFF756A65), height: 1.5)),
                  const SizedBox(height: 14),
                  TextButton.icon(
                    onPressed: () => openWhatsApp(),
                    style: TextButton.styleFrom(foregroundColor: primaryRed, padding: EdgeInsets.zero),
                    icon: const Icon(Icons.chat_bubble_outline, size: 17),
                    label: const Text('Hubungi melalui WhatsApp', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
              const SizedBox(height: 27),
              const Center(child: Text('SENTUHAN.STORIES', style: TextStyle(fontSize: 11, letterSpacing: 1.7, fontWeight: FontWeight.w700, color: primaryRed))),
              const SizedBox(height: 5),
              const Center(child: Text('Sentuhan rasa melalui stories  ·  Jambi, Indonesia', style: TextStyle(fontSize: 10, color: Color(0xFF928681)))),
            ])),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        height: 65,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: const Color(0xFFF2E7E3),
        selectedIndex: selectedIndex,
        onDestinationSelected: _openTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), selectedIcon: Icon(Icons.calendar_month), label: 'Booking'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String kicker;
  final String title;
  const _SectionHeading({required this.kicker, required this.title});
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(kicker, style: const TextStyle(fontSize: 9, letterSpacing: 1.7, color: Color(0xFF9B8179), fontWeight: FontWeight.w700)),
    const SizedBox(height: 5),
    Text(title, style: const TextStyle(fontSize: 21, height: 1.2, color: Color(0xFF302826), fontWeight: FontWeight.w600, letterSpacing: -.4)),
  ]);
}

class _EditorialCategory extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _EditorialCategory({required this.number, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(13, 13, 10, 13),
      decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFECE5E1)), borderRadius: BorderRadius.circular(3)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(number, style: const TextStyle(fontSize: 10, color: primaryRed, letterSpacing: 1)),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF342B28))),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(fontSize: 10, color: Color(0xFF928681))),
      ]),
    ),
  );
}

// ==========================================
// KARTU PAKET - TAMPILAN EDITORIAL
// ==========================================


class ServiceCard extends StatelessWidget {
  final ServicePackage service;
  const ServiceCard({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE9E1DD)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF641A20).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: const BoxDecoration(
              color: Color(0xFF641A20),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(7),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name.toUpperCase(),
                        style: const TextStyle(
                          color: Color(0xFFE8C9BE),
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        service.description,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.arrow_outward,
                  color: Color(0xFFE8C9BE),
                  size: 19,
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MULAI DARI',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.5,
                    color: Color(0xFF91857F),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  formatRupiah(service.price),
                  style: const TextStyle(
                    fontSize: 24,
                    color: primaryRed,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),

                const SizedBox(height: 17),
                const Divider(color: Color(0xFFECE5E1)),
                const SizedBox(height: 12),

                const Text(
                  'YANG KAMU DAPATKAN',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 1.3,
                    color: primaryRed,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 13),

                ...service.features.map(
                  (feature) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle,
                          size: 15,
                          color: primaryRed,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            feature,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: Color(0xFF625954),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ServiceDetailPage(
                          service: service,
                        ),
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryRed,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    child: const Text(
                      'LIHAT PAKET & BOOKING',
                      style: TextStyle(
                        fontSize: 10,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// DETAIL PAKET DAN BOOKING WHATSAPP
// ==========================================


class ServiceDetailPage extends StatelessWidget {
  final ServicePackage service;

  const ServiceDetailPage({
    super.key,
    required this.service,
  });

  Future<void> booking(BuildContext context) async {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CartPage(
          initialPackageName: service.name,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF8),
      appBar: AppBar(
        title: const Text(
          'Detail Paket',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        backgroundColor: const Color(0xFFFCFAF8),
        foregroundColor: darkRed,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // HEADER PAKET
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF641A20),
                    primaryRed,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    service.icon,
                    size: 65,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 13),
                  Text(
                    service.name.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // NAMA DAN DESKRIPSI
            Text(
              service.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: darkRed,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              service.description,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFF827772),
              ),
            ),

            const SizedBox(height: 22),

            // HARGA PAKET
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: const Color(0xFFECE5E1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HARGA PAKET',
                    style: TextStyle(
                      fontSize: 10,
                      letterSpacing: 1.4,
                      color: Color(0xFF91857F),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatRupiah(service.price),
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                      color: primaryRed,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // FASILITAS
            const Text(
              'FASILITAS PAKET',
              style: TextStyle(
                fontSize: 11,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w700,
                color: primaryRed,
              ),
            ),
            const SizedBox(height: 15),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: const Color(0xFFECE5E1),
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                children: [
                  ...service.features.map(
                    (feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: primaryRed,
                            size: 17,
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Text(
                              feature,
                              style: const TextStyle(
                                fontSize: 12,
                                height: 1.5,
                                color: Color(0xFF625954),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 23),

            // INFORMASI BOOKING
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF3E9E8),
                borderRadius: BorderRadius.circular(5),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: primaryRed,
                    size: 19,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Jadwal dan ketersediaan layanan akan dikonfirmasi langsung oleh admin.',
                      style: TextStyle(
                        color: darkRed,
                        fontSize: 12,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // TOMBOL BOOKING
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => booking(context),
                icon: const Icon(
                  Icons.calendar_month_outlined,
                  size: 19,
                ),
                label: const Text(
                  'ISI FORMULIR BOOKING',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            const Center(
              child: Text(
                'SENTUHAN.STORIES',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1.5,
                  color: Color(0xFF91857F),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
