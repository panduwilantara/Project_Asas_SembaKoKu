class Produk {
  final int id;
  final int kategoriId;
  final String namaKategori;
  final String nama;
  final double harga;
  final int stok;
  final String satuan;
  final String? foto;
  final String? deskripsi;

  Produk({
    required this.id,
    required this.kategoriId,
    required this.namaKategori,
    required this.nama,
    required this.harga,
    required this.stok,
    required this.satuan,
    this.foto,
    this.deskripsi,
  });

  factory Produk.fromJson(Map<String, dynamic> json) {
    return Produk(
      id: json['id'],
      kategoriId: json['kategori_id'],
      namaKategori: json['nama_kategori'] ?? '-',
      nama: json['nama'],
      harga: double.parse(json['harga'].toString()),
      stok: json['stok'],
      satuan: json['satuan'],
      foto: json['foto'],
      deskripsi: json['deskripsi'],
    );
  }
}
