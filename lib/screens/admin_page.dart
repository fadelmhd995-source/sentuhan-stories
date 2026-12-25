import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

const Color adminRed = Color(0xFF801D24);
const String adminEmail = 'fadelmhd995@gmail.com';
const bookingStatuses = ['Menunggu Konfirmasi', 'Diproses', 'Disetujui', 'Ditolak'];

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  Color statusColor(String status) {
    switch (status) {
      case 'Ditolak': return Colors.red;
      case 'Disetujui': return Colors.green;
      case 'Diproses':
      case 'Menunggu Konfirmasi': return Colors.orange;
      default: return Colors.grey;
    }
  }

  Future<void> _contact(String phone, String customer) async {
    var number = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.startsWith('0')) number = '62${number.substring(1)}';
    final uri = Uri.parse('https://wa.me/$number?text=${Uri.encodeComponent('Halo $customer, kami dari SENTUHAN.STORIES ingin menindaklanjuti booking Anda.')}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email?.toLowerCase() != adminEmail) {
      return const Scaffold(body: Center(child: Text('Akses hanya untuk Admin.')));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF8),
      appBar: AppBar(title: const Text('Booking masuk'), backgroundColor: const Color(0xFFFCFAF8), foregroundColor: const Color(0xFF302826)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('bookings').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return const Center(child: Text('Gagal memuat booking. Periksa aturan Firestore.'));
          final docs = [...?snapshot.data?.docs];
          docs.sort((a, b) {
            final aa = a.data()['createdAt'];
            final bb = b.data()['createdAt'];
            if (aa is! Timestamp) return 1;
            if (bb is! Timestamp) return -1;
            return bb.compareTo(aa);
          });
          if (docs.isEmpty) return const Center(child: Text('Belum ada booking masuk.'));
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 26),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final d = doc.data();
              final status = d['status'] ?? bookingStatuses.first;
              final color = statusColor(status);
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: const BorderSide(color: Color(0xFFECE5E1))),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Booking #${doc.id.substring(0, 8)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    const Divider(),
                    Text('Nama: ${d['customerName'] ?? '-'}'),
                    Text('Pasangan: ${d['partnerName'] ?? '-'}'),
                    Text('WhatsApp: ${d['phone'] ?? '-'}'),
                    Text('Acara: ${d['eventType'] ?? '-'}'),
                    Text('Tanggal: ${_date(d['eventDate'])}'),
                    Text('Lokasi: ${d['location'] ?? '-'}'),
                    Text('Paket: ${d['packageName'] ?? '-'}'),
                    Text('Harga: Rp ${d['packagePrice'] ?? 0}'),
                    if ((d['notes'] ?? '').toString().isNotEmpty) Text('Catatan: ${d['notes']}'),
                    const SizedBox(height: 10),
                    Row(children: [
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: color.withValues(alpha: .14), borderRadius: BorderRadius.circular(18)),
                        child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold))),
                      const Spacer(),
                      IconButton(tooltip: 'Hubungi pelanggan', onPressed: () => _contact(d['phone'] ?? '', d['customerName'] ?? 'Pelanggan'), icon: const Icon(Icons.chat, color: Colors.green)),
                    ]),
                    DropdownButtonFormField<String>(
                      initialValue: bookingStatuses.contains(status) ? status : bookingStatuses.first,
                      decoration: const InputDecoration(labelText: 'Ubah status', border: OutlineInputBorder()),
                      items: bookingStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (next) async {
                        if (next == null) return;
                        try {
                          await FirebaseFirestore.instance.collection('bookings').doc(doc.id).update({'status': next, 'updatedAt': FieldValue.serverTimestamp()});
                          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Status booking diperbarui.')));
                        } catch (e) {
                          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengubah status: $e')));
                        }
                      },
                    ),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _date(dynamic value) {
    if (value is! Timestamp) return '-';
    final d = value.toDate();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}
