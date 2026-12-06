import { Pool } from "pg";
import dotenv from "dotenv";

dotenv.config();

const pool = new Pool({
  host: "142.93.216.56", // <--- IP LANGSUNG DARI DNS.GOOGLE
  port: Number(process.env.DB_PORT) || 17531,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  ssl: {
    rejectUnauthorized: false,
  },
  family: 4,
} as any);

pool
  .connect()
  .then((client) => {
    console.log("berhasil terhubung ke database postgresql (aiven)!");
    client.release();
  })
  .catch((err) => {
    console.error("gagal terhubung ke database:", err.message);
  });

export default {
  query: (text: string, params?: any[]) => pool.query(text, params),
  pool: pool,
};
