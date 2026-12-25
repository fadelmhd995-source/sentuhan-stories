import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const Color bookingRed = Color(0xFF801D24);
const Color bookingCream = Color(0xFFF7F3F0);

class CartPage extends StatefulWidget {
  final String? initialPackageName;
  const CartPage({super.key, this.initialPackageName});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _partner = TextEditingController();
  final _phone = TextEditingController();
  final _location = TextEditingController();
  final _notes = TextEditingController();

  static const packages = <String, int>{
    'Package 1 - Engagement / Prewedding': 450000,
    'Package 2 - Akad & Resepsi (1 Hari)': 550000,
    'Package 3 - Akad & Resepsi (Beda Hari)': 650000,
  };

  static const eventTypes = ['Wedding', 'Birthday', 'Graduation', 'All Event'];
  String? _package;
  String _eventType = 'Wedding';
  DateTime? _eventDate;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialPackageName;
    if (initial != null) {
      _package = packages.keys.firstWhere(
        (key) => key.startsWith(initial),
        orElse: () => packages.keys.first,
      );
    } else {
      _package = packages.keys.first;
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  String _dateText() {
    if (_eventDate == null) return 'Pilih tanggal acara';
    final d = _eventDate!;
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;
    if (_eventDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal acara wajib dipilih.')),
      );
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu.')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final price = packages[_package]!;
      await FirebaseFirestore.instance.collection('bookings').add({
        'userId': user.uid,
        'customerName': _name.text.trim(),
        'partnerName': _partner.text.trim(),
        'phone': _phone.text.trim(),
        'eventType': _eventType,
        'eventDate': Timestamp.fromDate(_eventDate!),
        'location': _location.text.trim(),
        'packageName': _package,
        'packagePrice': price,
        'notes': _notes.text.trim(),
        'status': 'Menunggu Konfirmasi',
        'createdAt': FieldValue.serverTimestamp(),
      }).timeout(
        const Duration(seconds: 25),
        onTimeout: () {
          throw Exception(
            'Koneksi Firebase terlalu lama. Periksa riwayat booking sebelum mencoba lagi.',
          );
        },
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Booking berhasil dikirim! Pantau status di menu Riwayat.'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim booking: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _partner.dispose();
    _phone.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final price = packages[_package] ?? 0;
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAF8),
      appBar: AppBar(
        title: const Text('Booking layanan'),
        backgroundColor: const Color(0xFFFCFAF8),
        foregroundColor: const Color(0xFF302826),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const Text('DETAIL ACARA', style: TextStyle(fontSize: 10, letterSpacing: 1.6, color: bookingRed, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Ceritakan rencana harimu.', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w600, color: Color(0xFF302826))),
            const SizedBox(height: 7),
            const Text('Isi informasi berikut agar tim kami dapat menyiapkan dokumentasi yang sesuai.', style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF827873))),
            const SizedBox(height: 22),
            _field(_name, 'Nama Lengkap', Icons.person),
            _field(_partner, 'Nama Pasangan (opsional)', Icons.favorite, required: false),
            _field(_phone, 'Nomor WhatsApp', Icons.phone, phone: true),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _eventType,
              decoration: const InputDecoration(labelText: 'Jenis Acara', border: OutlineInputBorder()),
              items: eventTypes.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
              onChanged: (v) => setState(() => _eventType = v ?? 'Wedding'),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _package,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Pilih Paket', border: OutlineInputBorder()),
              items: packages.keys.map((v) => DropdownMenuItem(value: v, child: Text(v, overflow: TextOverflow.ellipsis))).toList(),
              onChanged: (v) => setState(() => _package = v),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_month, color: bookingRed),
                title: const Text('Tanggal Acara'),
                subtitle: Text(_dateText()),
                trailing: const Icon(Icons.chevron_right),
                onTap: _pickDate,
              ),
            ),
            const SizedBox(height: 12),
            _field(_location, 'Lokasi Acara', Icons.location_on),
            _field(_notes, 'Catatan tambahan (opsional)', Icons.notes, required: false, maxLines: 3),
            Card(
              child: ListTile(
                title: const Text('Harga Paket'),
                trailing: Text('Rp ${price.toString()}',
                  style: const TextStyle(color: bookingRed, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _loading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: bookingRed, foregroundColor: Colors.white, elevation: 0, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero)),
                child: _loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('KIRIM BOOKING'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String label, IconData icon,
      {bool required = true, bool phone = false, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: phone ? TextInputType.phone : TextInputType.text,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon, size: 19, color: bookingRed), filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: Color(0xFFE6DEDA))), enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9), borderSide: const BorderSide(color: Color(0xFFE6DEDA)))),
        validator: (value) {
          if (required && (value == null || value.trim().isEmpty)) return '$label wajib diisi';
          if (phone && value != null && !RegExp(r'^[0-9+]{10,15}$').hasMatch(value.trim())) return 'Nomor WhatsApp tidak valid';
          return null;
        },
      ),
    );
  }
}
