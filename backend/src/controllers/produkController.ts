import { Request, Response } from "express";
import db from "../config/db";
import cloudinary from "../config/cloudinary";

export const getAllProduk = async (req: Request, res: Response) => {
  try {
    const result: any = await db.query(`
      select produk.id, produk.nama, produk.harga, produk.stok, produk.satuan, produk.foto, produk.deskripsi, produk.kategori_id, kategori.nama_kategori 
      from produk 
      join kategori on produk.kategori_id = kategori.id
    `);

    res.status(200).json({
      success: true,
      message: "berhasil mengambil data produk",
      data: result.rows, 
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "terjadi kesalahan",
      error: error.message,
    });
  }
};

export const getProdukById = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const result: any = await db.query(
      `select produk.id, produk.nama, produk.harga, produk.stok, produk.satuan, produk.foto, produk.deskripsi, produk.kategori_id, kategori.nama_kategori 
       from produk 
       join kategori on produk.kategori_id = kategori.id 
       where produk.id = $1`,
      [id],
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "produk tidak ditemukan",
      });
    }

    res.status(200).json({
      success: true,
      message: "detail produk",
      data: result.rows[0],
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "terjadi kesalahan",
      error: error.message,
    });
  }
};

export const createProduk = async (req: Request, res: Response) => {
  try {
    const { kategori_id, nama, harga, stok, satuan, deskripsi } = req.body;
    const file = req.file;

    if (!kategori_id || !nama || !harga || !stok || !satuan) {
      return res.status(400).json({
        success: false,
        message: "semua field wajib diisi kecuali deskripsi dan foto!",
      });
    }

    let fotoUrl = null;
    if (file) {
      fotoUrl = file.path;
    }

    const result: any = await db.query(
      "insert into produk (kategori_id, nama, harga, stok, satuan, foto, deskripsi) values ($1, $2, $3, $4, $5, $6, $7) returning id",
      [kategori_id, nama, harga, stok, satuan, fotoUrl, deskripsi || null],
    );

    res.status(201).json({
      success: true,
      message: "produk berhasil ditambahkan",
      data: { id: result.rows[0].id },
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "terjadi kesalahan",
      error: error.message,
    });
  }
};

export const updateProduk = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const { kategori_id, nama, harga, stok, satuan, deskripsi } = req.body;
    const file = req.file;

    const oldProduk: any = await db.query(
      "select * from produk where id = $1",
      [id],
    );

    if (oldProduk.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "produk tidak ditemukan",
      });
    }

    let fotoUrl = oldProduk.rows[0].foto;

    if (file) {
      if (fotoUrl) {
        const publicId = fotoUrl.split("/").pop()?.split(".")[0];
        if (publicId) {
          await cloudinary.uploader.destroy(`sembakoku/${publicId}`);
        }
      }
      fotoUrl = file.path;
    }

    await db.query(
      "update produk set kategori_id = $1, nama = $2, harga = $3, stok = $4, satuan = $5, foto = $6, deskripsi = $7 where id = $8",
      [kategori_id, nama, harga, stok, satuan, fotoUrl, deskripsi || null, id],
    );

    res.status(200).json({
      success: true,
      message: "produk berhasil diperbarui",
      data: null,
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "terjadi kesalahan",
      error: error.message,
    });
  }
};

export const deleteProduk = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;

    const oldProduk: any = await db.query(
      "select * from produk where id = $1",
      [id],
    );

    if (oldProduk.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: "produk tidak ditemukan",
      });
    }

    const fotoUrl = oldProduk.rows[0].foto;
    if (fotoUrl) {
      const publicId = fotoUrl.split("/").pop()?.split(".")[0];
      if (publicId) {
        await cloudinary.uploader.destroy(`sembakoku/${publicId}`);
      }
    }

    await db.query("delete from produk where id = $1", [id]);

    res.status(200).json({
      success: true,
      message: "produk berhasil dihapus",
      data: null,
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "produk tidak bisa dihapus karena masih terkait dengan pesanan",
      error: error.message,
    });
  }
};
