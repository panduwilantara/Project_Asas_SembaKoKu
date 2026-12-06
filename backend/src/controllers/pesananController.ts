import { Request, Response } from "express";
import { Pool } from "pg";
import db from "../config/db";

export const createPesanan = async (req: Request, res: Response) => {
  // Mengambil client dari pool PostgreSQL untuk Transaksi
  const client = await (db as any).pool.connect();

  try {
    await client.query("BEGIN");

    const userId = (req as any).user.id;
    const { items } = req.body;

    if (!items || items.length === 0) {
      await client.query("ROLLBACK");
      return res
        .status(400)
        .json({ success: false, message: "keranjang belanja kosong!" });
    }

    let totalHarga = 0;

    // 1. Validasi stok
    for (const item of items) {
      const produkResult: any = await client.query(
        "select stok, harga from produk where id = $1",
        [item.produk_id],
      );

      if (produkResult.rows.length === 0) {
        await client.query("ROLLBACK");
        return res
          .status(404)
          .json({
            success: false,
            message: `produk dengan id ${item.produk_id} tidak ditemukan`,
          });
      }

      if (produkResult.rows[0].stok < item.jumlah) {
        await client.query("ROLLBACK");
        return res
          .status(400)
          .json({
            success: false,
            message: `stok produk id ${item.produk_id} tidak mencukupi`,
          });
      }

      totalHarga += produkResult.rows[0].harga * item.jumlah;
    }

    // 2. Simpan ke tabel pesanan
    const pesananResult: any = await client.query(
      "insert into pesanan (user_id, total_harga, status) values ($1, $2, 'menunggu') returning id",
      [userId, totalHarga],
    );
    const pesananId = pesananResult.rows[0].id;

    // 3. Simpan ke pesanan_detail dan kurangi stok
    for (const item of items) {
      const produkResult: any = await client.query(
        "select harga from produk where id = $1",
        [item.produk_id],
      );
      const subtotal = produkResult.rows[0].harga * item.jumlah;

      await client.query(
        "insert into pesanan_detail (pesanan_id, produk_id, jumlah, subtotal) values ($1, $2, $3, $4)",
        [pesananId, item.produk_id, item.jumlah, subtotal],
      );

      await client.query("update produk set stok = stok - $1 where id = $2", [
        item.jumlah,
        item.produk_id,
      ]);
    }

    await client.query("COMMIT");

    res.status(201).json({
      success: true,
      message: "pesanan berhasil dibuat!",
      data: { pesanan_id: pesananId, total_harga: totalHarga },
    });
  } catch (error: any) {
    await client.query("ROLLBACK");
    res
      .status(500)
      .json({
        success: false,
        message: "terjadi kesalahan",
        error: error.message,
      });
  } finally {
    client.release();
  }
};

export const getPesananByUser = async (req: Request, res: Response) => {
  try {
    const userId = (req as any).user.id;
    const role = (req as any).user.role;

    let query = `
      select p.id, p.total_harga, p.status, p.bukti_bayar, p.created_at, u.nama as nama_pelanggan 
      from pesanan p 
      join users u on p.user_id = u.id
    `;
    let params = [];

    if (role !== "admin") {
      query += " where p.user_id = $1";
      params.push(userId);
    }

    query += " order by p.created_at desc";

    const result: any = await db.query(query, params);
    res
      .status(200)
      .json({
        success: true,
        message: "berhasil mengambil data pesanan",
        data: result.rows,
      });
  } catch (error: any) {
    res
      .status(500)
      .json({
        success: false,
        message: "terjadi kesalahan",
        error: error.message,
      });
  }
};

export const getDetailPesanan = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const headerResult: any = await db.query(
      "select * from pesanan where id = $1",
      [id],
    );

    if (headerResult.rows.length === 0) {
      return res
        .status(404)
        .json({ success: false, message: "pesanan tidak ditemukan" });
    }

    const detailResult: any = await db.query(
      `
      select pd.jumlah, pd.subtotal, pr.nama, pr.foto, pr.satuan 
      from pesanan_detail pd 
      join produk pr on pd.produk_id = pr.id 
      where pd.pesanan_id = $1
    `,
      [id],
    );

    res.status(200).json({
      success: true,
      message: "detail pesanan",
      data: { ...headerResult.rows[0], items: detailResult.rows },
    });
  } catch (error: any) {
    res
      .status(500)
      .json({
        success: false,
        message: "terjadi kesalahan",
        error: error.message,
      });
  }
};

export const uploadBuktiBayar = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const file = req.file;
    if (!file)
      return res
        .status(400)
        .json({ success: false, message: "file tidak ditemukan" });

    await db.query("update pesanan set bukti_bayar = $1 where id = $2", [
      file.path,
      id,
    ]);
    res
      .status(200)
      .json({
        success: true,
        message: "bukti bayar berhasil diupload",
        data: null,
      });
  } catch (error: any) {
    res.status(500).json({ success: false, message: error.message });
  }
};

export const updateStatusPesanan = async (req: Request, res: Response) => {
  try {
    const { id } = req.params;
    const { status } = req.body;
    await db.query("update pesanan set status = $1 where id = $2", [
      status,
      id,
    ]);
    res
      .status(200)
      .json({
        success: true,
        message: "status pesanan diperbarui",
        data: null,
      });
  } catch (error: any) {
    res.status(500).json({ success: false, message: error.message });
  }
};
