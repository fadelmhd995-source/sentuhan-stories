import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

const Color detailRed = Color(0xFF801D24);

class TransactionDetailPage extends StatelessWidget {
  final Map<String, dynamic> data;
  const TransactionDetailPage({super.key, required this.data});

  String dateText(dynamic value) {
    if (value is! Timestamp) return '-';
    final d = value.toDate();
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final status = data['status'] ?? 'Menunggu Konfirmasi';
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Booking'), backgroundColor: detailRed, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Informasi Booking', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: detailRed)),
          const Divider(height: 24),
          _row('Nama Pemesan', data['customerName']),
          _row('Nama Pasangan', data['partnerName']),
          _row('Nomor WhatsApp', data['phone']),
          _row('Jenis Acara', data['eventType']),
          _row('Tanggal Acara', dateText(data['eventDate'])),
          _row('Lokasi Acara', data['location']),
          _row('Paket', data['packageName']),
          _row('Harga', 'Rp ${data['packagePrice'] ?? 0}'),
          _row('Status', status),
          _row('Catatan', data['notes']),
        ]))),
      ]),
    );
  }

  Widget _row(String label, dynamic value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Expanded(child: Text(label, style: const TextStyle(color: Colors.black54))),
      const SizedBox(width: 12),
      Expanded(child: Text(value?.toString().isNotEmpty == true ? value.toString() : '-', textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600))),
    ]),
  );
}
