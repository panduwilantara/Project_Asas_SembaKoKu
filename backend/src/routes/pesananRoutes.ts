import { Router } from "express";
import {
  createPesanan,
  getPesananByUser,
  getDetailPesanan,
  uploadBuktiBayar,
  updateStatusPesanan,
} from "../controllers/pesananController";
import { verifyToken, verifyAdmin } from "../middlewares/authMiddleware";
import { upload } from "../config/cloudinary";

const router = Router();

router.post("/", verifyToken, createPesanan);
router.get("/", verifyToken, getPesananByUser);
router.get("/:id", verifyToken, getDetailPesanan);

router.post(
  "/:id/bukti-bayar",
  verifyToken,
  upload.single("bukti_bayar"),
  uploadBuktiBayar,
);
router.put("/:id/status", verifyToken, verifyAdmin, updateStatusPesanan);

export default router;
