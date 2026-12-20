import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'transaction_detail_page.dart';

const Color historyRed = Color(0xFF801D24);
const Color historyCream = Color(0xFFF7F3F0);

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  Color statusColor(String status) {
    switch (status) {
      case 'Ditolak': return Colors.red;
      case 'Disetujui': return Colors.green;
      case 'Diproses':
      case 'Menunggu Konfirmasi': return Colors.orange;
      default: return Colors.grey;
    }
  }

  String dateText(dynamic value) {
    if (value is! Timestamp) return '-';
    final d = value.toDate();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(body: Center(child: Text('Silakan login terlebih dahulu.')));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF8),
      appBar: AppBar(title: const Text('Riwayat booking'), backgroundColor: const Color(0xFFFCFAF8), foregroundColor: const Color(0xFF302826)),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('bookings').where('userId', isEqualTo: user.uid).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: historyRed));
          if (snapshot.hasError) return const Center(child: Text('Gagal memuat riwayat booking. Periksa koneksi atau aturan Firebase.'));
          final docs = [...?snapshot.data?.docs];
          docs.sort((a, b) {
            final aa = a.data()['createdAt'];
            final bb = b.data()['createdAt'];
            if (aa is! Timestamp) return 1;
            if (bb is! Timestamp) return -1;
            return bb.compareTo(aa);
          });
          if (docs.isEmpty) {
            return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.event_note, size: 70, color: Colors.grey),
              SizedBox(height: 12),
              Text('Belum ada booking', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              Text('Booking yang kamu kirim akan tampil di sini.'),
            ]));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final status = data['status'] ?? 'Menunggu Konfirmasi';
              final color = statusColor(status);
              return Card(
                margin: const EdgeInsets.only(bottom: 11),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4), side: const BorderSide(color: Color(0xFFECE5E1))),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                  leading: const Icon(Icons.event_note_outlined, color: historyRed, size: 23),
                  title: Text(data['packageName'] ?? 'Booking', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF342B28))),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 7),
                    child: Text('${data['eventType'] ?? '-'} • ${dateText(data['eventDate'])}\n${data['location'] ?? '-'}'),
                  ),
                  isThreeLine: true,
                  trailing: Container(
                    constraints: const BoxConstraints(maxWidth: 112),
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(color: color.withValues(alpha: .13), borderRadius: BorderRadius.circular(20)),
                    child: Text(status, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailPage(data: data))),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
