import { Request, Response } from "express";
import bcrypt from "bcrypt";
import jwt from "jsonwebtoken";
import db from "../config/db";

export const register = async (req: Request, res: Response) => {
  try {
    const { nama, email, password, no_hp } = req.body;

    if (!nama || !email || !password) {
      return res.status(400).json({
        success: false,
        message: "nama, email, dan password wajib diisi!",
      });
    }

    const existingUser: any = await db.query(
      "select * from users where email = $1",
      [email],
    );

    if (existingUser.rows.length > 0) {
      return res.status(400).json({
        success: false,
        message: "email sudah terdaftar!",
      });
    }

    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);
    const role_id = 2;

    await db.query(
      "insert into users (role_id, nama, email, password, no_hp) values ($1, $2, $3, $4, $5)",
      [role_id, nama, email, hashedPassword, no_hp || null],
    );

    res.status(201).json({
      success: true,
      message: "registrasi berhasil! silakan login.",
      data: null,
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "terjadi kesalahan pada server",
      error: error.message,
    });
  }
};

export const login = async (req: Request, res: Response) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: "email dan password wajib diisi!",
      });
    }

    const result: any = await db.query(
      `select users.id, users.nama, users.email, users.password, roles.nama_role as role 
       from users 
       join roles on users.role_id = roles.id 
       where users.email = $1`,
      [email],
    );

    const users = result.rows; 

    if (users.length === 0) {
      return res.status(401).json({
        success: false,
        message: "email atau password salah!",
      });
    }

    const user = users[0];
    const isMatch = await bcrypt.compare(password, user.password);

    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: "email atau password salah!",
      });
    }

    const secretKey = process.env.JWT_SECRET || "rahasia_super_aman_sembakoku";

    const token = jwt.sign({ id: user.id, role: user.role }, secretKey, {
      expiresIn: "1d",
    });

    res.status(200).json({
      success: true,
      message: "login berhasil!",
      data: {
        token: token,
        user: {
          id: user.id,
          nama: user.nama,
          email: user.email,
          role: user.role,
        },
      },
    });
  } catch (error: any) {
    res.status(500).json({
      success: false,
      message: "terjadi kesalahan pada server",
      error: error.message,
    });
  }
};
