import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  List<dynamic> _pesanan = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchPesanan();
  }

  void _fetchPesanan() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getPesanan();
    if (mounted) {
      setState(() {
        _pesanan = data;
        _isLoading = false;
      });
    }
  }

  String _formatRupiah(dynamic harga) {
    final format = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return format.format(double.parse(harga.toString()));
  }

  void _pilihDanUploadBukti(int pesananId) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      setState(() => _isLoading = true);
      final result = await ApiService.uploadBuktiBayar(pesananId, image.path);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result['message'])));
        _fetchPesanan();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Pesanan')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pesanan.isEmpty
          ? const Center(child: Text('Belum ada pesanan.'))
          : ListView.builder(
              itemCount: _pesanan.length,
              itemBuilder: (context, index) {
                final p = _pesanan[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    title: Text(
                      'Pesanan #${p['id']} - ${_formatRupiah(p['total_harga'])}',
                    ),
                    subtitle: Text(
                      'Status: ${p['status']}\nTanggal: ${p['created_at']}',
                    ),
                    isThreeLine: true,
                    trailing:
                        (p['status'] == 'menunggu' && p['bukti_bayar'] == null)
                        ? ElevatedButton(
                            onPressed: () => _pilihDanUploadBukti(p['id']),
                            child: const Text('Upload Bukti'),
                          )
                        : const Icon(Icons.check_circle, color: Colors.green),
                  ),
                );
              },
            ),
    );
  }
}
