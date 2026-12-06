import { Request, Response } from "express";
import db from "../config/db";

export const getAllKategori = async (req: Request, res: Response) => {
  try {
    const [rows]: any = await db.query("select * from kategori");
    res.status(200).json({
      success: true,
      message: "berhasil mengambil data kategori",
      data: rows,
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "terjadi kesalahan",
      error: error.message,
    });
  }
};

export const createKategori = async (req: Request, res: Response) => {
  try {
    const { nama_kategori } = req.body;

    if (!nama_kategori) {
      return res.status(400).json({
        success: false,
        message: "nama kategori wajib diisi!",
      });
    }

    const [result]: any = await db.query(
      "insert into kategori (nama_kategori) values (?)",
      [nama_kategori],
    );

    res.status(201).json({
      success: true,
      message: "kategori berhasil ditambahkan",
      data: { id: result.insertId, nama_kategori },
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "terjadi kesalahan",
      error: error.message,
    });
  }
};

export const updateKategori = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const { nama_kategori } = req.body;

    await db.query("update kategori set nama_kategori = ? where id = ?", [
      nama_kategori,
      id,
    ]);

    res.status(200).json({
      success: true,
      message: "kategori berhasil diperbarui",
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

export const deleteKategori = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;

    await db.query("delete from kategori where id = ?", [id]);

    res.status(200).json({
      success: true,
      message: "kategori berhasil dihapus",
      data: null,
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "kategori tidak bisa dihapus karena masih digunakan oleh produk",
      error: error.message,
    });
  }
};
