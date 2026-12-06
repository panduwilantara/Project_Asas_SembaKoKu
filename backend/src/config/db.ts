import { Pool } from "pg";
import dotenv from "dotenv";

dotenv.config();

const pool = new Pool({
  host: process.env.DB_HOST,
  port: Number(process.env.DB_PORT),
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  database: process.env.DB_NAME,
  ssl: {
    rejectUnauthorized: false,
  },
});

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
