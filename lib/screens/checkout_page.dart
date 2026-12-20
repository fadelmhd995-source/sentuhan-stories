
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';
import '../services/transaction_service.dart';

const Color checkoutGreen = Color(0xFF244D36);
const Color checkoutCream = Color(0xFFF5F5F0);

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  DateTime? _startDate;
  DateTime? _returnDate;
  bool _isLoading = false;

  Future<void> _selectDate(bool isStart) async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: isStart ? now : (_startDate ?? now),
      firstDate: isStart ? now : _startDate ?? now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (selected == null) return;

    setState(() {
      if (isStart) {
        _startDate = selected;

        if (_returnDate != null &&
            !_returnDate!.isAfter(selected)) {
          _returnDate = null;
        }
      } else {
        _returnDate = selected;
      }
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Pilih tanggal';

    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> _submitCheckout() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null || _returnDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih tanggal penyewaan.'),
        ),
      );
      return;
    }

    if (!_returnDate!.isAfter(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Tanggal pengembalian harus setelah tanggal sewa.',
          ),
        ),
      );
      return;
    }

    final cart = context.read<CartProvider>();

    if (cart.items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keranjang masih kosong.'),
        ),
      );
      return;
    }

    final days = _returnDate!.difference(_startDate!).inDays;
    final total = cart.totalPrice * days;

    final items = cart.items.entries.map((entry) {
      final product = cart.products[entry.key]!;

      return {
        'productId': product.id,
        'productName': product.title,
        'price': product.price,
        'quantity': entry.value,
      };
    }).toList();

    setState(() {
      _isLoading = true;
    });

    try {
      await TransactionService().saveTransaction(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        startDate: _startDate!,
        returnDate: _returnDate!,
        rentalDays: days,
        totalPrice: total,
        items: items,
      );

      if (!mounted) return;

      cart.clearCart();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Penyewaan berhasil disimpan!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan transaksi: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    final days = _startDate != null && _returnDate != null
        ? _returnDate!.difference(_startDate!).inDays
        : 0;

    final total = cart.totalPrice * days;

    return Scaffold(
      backgroundColor: checkoutCream,
      appBar: AppBar(
        title: const Text('Checkout Penyewaan'),
        backgroundColor: checkoutGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Data Penyewa',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Nomor WhatsApp',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nomor WhatsApp wajib diisi';
                  }

                  if (!RegExp(r'^[0-9+]{10,15}$')
                      .hasMatch(value.trim())) {
                    return 'Nomor WhatsApp tidak valid';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 15),

              TextFormField(
                controller: _addressController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.location_on),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Alamat wajib diisi';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 25),

              const Text(
                'Tanggal Penyewaan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                leading: const Icon(
                  Icons.calendar_month,
                  color: checkoutGreen,
                ),
                title: const Text('Tanggal Mulai Sewa'),
                subtitle: Text(_formatDate(_startDate)),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
                onTap: () => _selectDate(true),
              ),

              const SizedBox(height: 10),

              ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                leading: const Icon(
                  Icons.event_available,
                  color: checkoutGreen,
                ),
                title: const Text('Tanggal Pengembalian'),
                subtitle: Text(_formatDate(_returnDate)),
                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                ),
                onTap: _startDate == null
                    ? null
                    : () => _selectDate(false),
              ),

              const SizedBox(height: 25),

              const Text(
                'Ringkasan Biaya',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    children: [
                      _summaryRow(
                        'Harga per hari',
                        'Rp ${cart.totalPrice.toStringAsFixed(0)}',
                      ),
                      _summaryRow(
                        'Durasi sewa',
                        '$days hari',
                      ),
                      const Divider(),
                      _summaryRow(
                        'Total biaya',
                        'Rp ${total.toStringAsFixed(0)}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitCheckout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: checkoutGreen,
                    foregroundColor: Colors.white,
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text(
                          'Konfirmasi Penyewaan',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight:
                  bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight:
                  bold ? FontWeight.bold : FontWeight.normal,
              color: bold ? checkoutGreen : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
