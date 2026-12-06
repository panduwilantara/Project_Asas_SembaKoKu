import 'package:flutter/material.dart';
import '../models/produk.dart';
import '../services/api_service.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';
import 'tambah_produk_screen.dart';
import 'edit_produk_screen.dart';

class ProdukScreen extends StatefulWidget {
  final bool isAdmin;
  const ProdukScreen({super.key, required this.isAdmin});

  @override
  State<ProdukScreen> createState() => _ProdukScreenState();
}

class _ProdukScreenState extends State<ProdukScreen> {
  List<Produk> _listProduk = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchProduk();
  }

  void _fetchProduk() async {
    setState(() => _isLoading = true);
    final data = await ApiService.getProduk();

    if (mounted) {
      setState(() {
        _listProduk = data.map((json) => Produk.fromJson(json)).toList();
        _isLoading = false;
      });
    }
  }

  String _formatRupiah(double harga) {
    final format = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return format.format(harga);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'Kelola Produk' : 'Katalog Sembako'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _listProduk.isEmpty
          ? const Center(child: Text('Belum ada produk.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _listProduk.length,
              itemBuilder: (context, index) {
                final produk = _listProduk[index];
                return Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.grey, width: 0.5),
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: produk.foto != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              produk.foto!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          )
                        : const Icon(
                            Icons.image_not_supported,
                            size: 60,
                            color: Colors.grey,
                          ),
                    title: Text(
                      produk.nama,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${_formatRupiah(produk.harga)} / ${produk.satuan}\nStok: ${produk.stok}',
                    ),
                    isThreeLine: true,
                    trailing: widget.isAdmin
                        ? Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.black,
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          EditProdukScreen(produk: produk),
                                    ),
                                  ).then((_) => _fetchProduk());
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.black,
                                ),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Konfirmasi'),
                                      content: const Text(
                                        'Yakin ingin menghapus produk ini?',
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () =>
                                              Navigator.pop(context),
                                          child: const Text('Batal'),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            Navigator.pop(context);
                                            final result =
                                                await ApiService.hapusProduk(
                                                  produk.id,
                                                );
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    result['message'],
                                                  ),
                                                ),
                                              );
                                              _fetchProduk();
                                            }
                                          },
                                          child: const Text(
                                            'Hapus',
                                            style: TextStyle(
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          )
                        : ElevatedButton(
                            onPressed: () {
                              Provider.of<CartProvider>(
                                context,
                                listen: false,
                              ).tambahKeKeranjang(produk);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Ditambahkan ke keranjang'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              side: const BorderSide(color: Colors.black),
                            ),
                            child: const Text('Beli'),
                          ),
                  ),
                );
              },
            ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton(
              backgroundColor: Colors.black,
              foregroundColor: Colors.white,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TambahProdukScreen(),
                  ),
                ).then((_) => _fetchProduk());
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}
