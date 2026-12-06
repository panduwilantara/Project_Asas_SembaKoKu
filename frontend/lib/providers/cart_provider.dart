import 'package:flutter/material.dart';
import '../models/produk.dart';

class CartItem {
  final Produk produk;
  int jumlah;

  CartItem({required this.produk, required this.jumlah});
}

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  double get totalHarga {
    double total = 0;
    for (var item in _items) {
      total += item.produk.harga * item.jumlah;
    }
    return total;
  }

  void tambahKeKeranjang(Produk produk) {
    final index = _items.indexWhere((item) => item.produk.id == produk.id);
    if (index >= 0) {
      _items[index].jumlah++;
    } else {
      _items.add(CartItem(produk: produk, jumlah: 1));
    }
    notifyListeners();
  }

  void kurangDariKeranjang(Produk produk) {
    final index = _items.indexWhere((item) => item.produk.id == produk.id);
    if (index >= 0) {
      if (_items[index].jumlah > 1) {
        _items[index].jumlah--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
