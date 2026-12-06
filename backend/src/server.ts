import express, { Application, Request, Response } from "express";
import cors from "cors";
import "./config/db";
import authRoutes from "./routes/authRoutes";
import pesananRoutes from "./routes/pesananRoutes";
import kategoriRoutes from "./routes/kategoriRoutes";
import produkRoutes from "./routes/produkRoutes";

const app: Application = express();
const PORT = process.env.PORT || 5001;

app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

app.use("/api/auth", authRoutes);
app.use("/api/kategori", kategoriRoutes);
app.use("/api/produk", produkRoutes);
app.use("/api/pesanan", pesananRoutes);

app.get("/", (req, res) => {
  res
    .status(200)
    .json({ success: true, message: "selamat datang di rest api sembakoku!" });
});

if (process.env.NODE_ENV !== "production") {
  const PORT = process.env.PORT || 5001;
  app.listen(PORT, () => {
    console.log(`server berjalan di http://localhost:${PORT}`);
  });
}

export default app;
