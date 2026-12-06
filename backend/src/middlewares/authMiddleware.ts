import { Request, Response, NextFunction } from "express";
import jwt from "jsonwebtoken";

export const verifyToken = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  const authHeader = req.headers["authorization"];
  const token = authHeader && authHeader.split(" ")[1];

  if (!token) {
    return res.status(401).json({
      success: false,
      message: "akses ditolak, token tidak ditemukan!",
    });
  }

  const secretKey = process.env.JWT_SECRET || "rahasia_super_aman_sembakoku";

  jwt.verify(token, secretKey, (err, decoded) => {
    if (err) {
      return res.status(403).json({
        success: false,
        message: "token tidak valid atau kadaluarsa!",
      });
    }
    (req as any).user = decoded;
    next();
  });
};

export const verifyAdmin = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  const user = (req as any).user;
  if (user && user.role === "admin") {
    next();
  } else {
    return res.status(403).json({
      success: false,
      message: "akses ditolak, hanya admin yang diizinkan!",
    });
  }
};
