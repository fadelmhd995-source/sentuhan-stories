
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveTransaction({
    required String name,
    required String phone,
    required String address,
    required DateTime startDate,
    required DateTime returnDate,
    required int rentalDays,
    required double totalPrice,
    required List<Map<String, dynamic>> items,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    try {
      await _firestore
          .collection('transactions')
          .add({
            'userId': user.uid,
            'name': name,
            'phone': phone,
            'address': address,
            'startDate': Timestamp.fromDate(startDate),
            'returnDate': Timestamp.fromDate(returnDate),
            'rentalDays': rentalDays,
            'totalPrice': totalPrice,
            'items': items,
            'status': 'Menunggu Konfirmasi',
            'createdAt': FieldValue.serverTimestamp(),
          })
          .timeout(
            const Duration(seconds: 25),
            onTimeout: () {
              throw Exception(
                'Koneksi ke server terlalu lama. Periksa internet kamu.',
              );
            },
          );
    } catch (e) {
      throw Exception('Gagal menyimpan transaksi: $e');
    }
  }
}
