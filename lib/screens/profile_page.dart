
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'admin_page.dart';

const Color profileRed = Color(0xFF801D24);

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isAdmin =
        user?.email?.toLowerCase() == 'fadelmhd995@gmail.com';

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF8),
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: const Color(0xFFFCFAF8),
        foregroundColor: const Color(0xFF302826),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: [
          // IDENTITAS BRAND
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
            decoration: const BoxDecoration(
              color: Color(0xFF641A20),
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
            child: Column(
              children: [
                Image.asset(
                  'assets/images/sentuhan_stories_logo.png',
                  height: 68,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.camera_alt_outlined,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 13),
                const Text(
                  'SENTUHAN.STORIES',
                  style: TextStyle(
                    color: Colors.white,
                    letterSpacing: 1.6,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Sentuhan rasa melalui stories',
                  style: TextStyle(
                    color: Color(0xFFE8D8D3),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // INFORMASI AKUN
          const Text(
            'AKUN',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.6,
              color: profileRed,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),

          _ProfileInfo(
            icon: Icons.mail_outline,
            title: 'Email',
            value: user?.email ?? '-',
          ),
          const SizedBox(height: 9),

          _ProfileInfo(
            icon: Icons.verified_user_outlined,
            title: 'Jenis akun',
            value: isAdmin ? 'Administrator' : 'Pelanggan',
          ),

          if (isAdmin) ...[
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminPage(),
                  ),
                ),
                icon: const Icon(
                  Icons.dashboard_outlined,
                  size: 18,
                ),
                label: const Text('Buka dashboard admin'),
                style: ElevatedButton.styleFrom(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.zero,
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 26),

          // KELUAR AKUN
          OutlinedButton.icon(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout, size: 17),
            label: const Text('Keluar dari akun'),
            style: OutlinedButton.styleFrom(
              foregroundColor: profileRed,
              side: const BorderSide(
                color: Color(0xFFD8C6C0),
              ),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),

          const SizedBox(height: 30),

          // INFORMASI DAN KONTAK
          const Divider(color: Color(0xFFE6DCD7)),
          const SizedBox(height: 18),

          const Text(
            'INFORMASI & KONTAK',
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 1.6,
              color: profileRed,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),

          const _ProfileInfo(
            icon: Icons.camera_alt_outlined,
            title: 'Instagram',
            value: '@sentuhan.stories',
          ),
          const SizedBox(height: 9),

          const _ProfileInfo(
            icon: Icons.phone_outlined,
            title: 'WhatsApp Booking',
            value: '081539910540',
          ),
          const SizedBox(height: 9),

          const _ProfileInfo(
            icon: Icons.location_on_outlined,
            title: 'Lokasi',
            value: 'Jambi, Indonesia',
          ),

          const SizedBox(height: 25),

          const Center(
            child: Column(
              children: [
                Text(
                  'SENTUHAN.STORIES',
                  style: TextStyle(
                    color: profileRed,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Capture moment, create memories.',
                  style: TextStyle(
                    color: Color(0xFF91857F),
                    fontSize: 10,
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

class _ProfileInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _ProfileInfo({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFFECE5E1),
        ),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: profileRed,
            size: 19,
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF91857F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF342B28),
                    fontWeight: FontWeight.w600,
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
