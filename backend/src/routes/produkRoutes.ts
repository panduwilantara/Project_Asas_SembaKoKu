import { Router } from "express";
import {
  getAllProduk,
  getProdukById,
  createProduk,
  updateProduk,
  deleteProduk,
} from "../controllers/produkController";
import { verifyToken, verifyAdmin } from "../middlewares/authMiddleware";
import { upload } from "../config/cloudinary";

const router = Router();

router.get("/", getAllProduk);
router.get("/:id", getProdukById);
router.post("/", verifyToken, verifyAdmin, upload.single("foto"), createProduk);
router.put(
  "/:id",
  verifyToken,
  verifyAdmin,
  upload.single("foto"),
  updateProduk,
);
router.delete("/:id", verifyToken, verifyAdmin, deleteProduk);

export default router;
