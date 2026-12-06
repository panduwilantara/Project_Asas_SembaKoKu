import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'produk_screen.dart';
import 'kelola_pesanan_screen.dart';
import 'cart_screen.dart';
import 'riwayat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _role = '';
  String _nama = '';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() async {
    final role = await ApiService.getRole();
    final nama = await ApiService.getNama();
    if (mounted) {
      setState(() {
        _role = role ?? 'pelanggan';
        _nama = nama ?? 'Pengguna';
      });
    }
  }

  void _handleLogout() async {
    await ApiService.logout();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Background abu-abu terang
      body: SafeArea(
        child: Column(
          children: [
            // --- HEADER BARU YANG FLOATING ---
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 12.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Halo, $_nama',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.logout,
                        color: Colors.black87,
                        size: 20,
                      ),
                      onPressed: _handleLogout,
                    ),
                  ),
                ],
              ),
            ),

            // --- ISI DASHBOARD ---
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: _role == 'admin'
                    ? _buildAdminMenu()
                    : _buildPelangganMenu(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        const Text(
          'Dashboard Admin',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        _buildMenuCard(
          icon: Icons.inventory,
          title: 'Kelola Produk',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProdukScreen(isAdmin: true),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.receipt_long,
          title: 'Kelola Pesanan',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const KelolaPesananScreen(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPelangganMenu() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 10),
        const Text(
          'Katalog Sembako',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        _buildMenuCard(
          icon: Icons.storefront,
          title: 'Lihat Katalog & Belanja',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProdukScreen(isAdmin: false),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.shopping_cart,
          title: 'Keranjang Belanja',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CartScreen()),
          ),
        ),
        const SizedBox(height: 12),
        _buildMenuCard(
          icon: Icons.history,
          title: 'Riwayat Pesanan',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const RiwayatScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.transparent),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(icon, size: 28, color: Colors.black),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
