import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class KelolaPesananScreen extends StatefulWidget {
  const KelolaPesananScreen({super.key});

  @override
  State<KelolaPesananScreen> createState() => _KelolaPesananScreenState();
}

class _KelolaPesananScreenState extends State<KelolaPesananScreen> {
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

  void _ubahStatus(int id, String statusBaru) async {
    final result = await ApiService.updateStatusPesanan(id, statusBaru);
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(result['message'])));
      _fetchPesanan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Pesanan')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: _pesanan.length,
              itemBuilder: (context, index) {
                final p = _pesanan[index];
                return Card(
                  margin: const EdgeInsets.all(8),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(
                          'Pesanan #${p['id']} (${p['nama_pelanggan']})',
                        ),
                        subtitle: Text(
                          'Total: ${_formatRupiah(p['total_harga'])}\nStatus: ${p['status']}',
                        ),
                        isThreeLine: true,
                      ),
                      if (p['bukti_bayar'] != null)
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.network(
                            p['bukti_bayar'],
                            height: 100,
                            errorBuilder: (c, o, s) =>
                                const Text('Gagal load gambar'),
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () => _ubahStatus(p['id'], 'diproses'),
                            child: const Text('Proses'),
                          ),
                          ElevatedButton(
                            onPressed: () => _ubahStatus(p['id'], 'dikirim'),
                            child: const Text('Kirim'),
                          ),
                          ElevatedButton(
                            onPressed: () => _ubahStatus(p['id'], 'selesai'),
                            child: const Text('Selesai'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
