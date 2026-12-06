import { Router } from "express";
import {
  getAllKategori,
  createKategori,
  updateKategori,
  deleteKategori,
} from "../controllers/kategoriController";
import { verifyToken, verifyAdmin } from "../middlewares/authMiddleware";

const router = Router();

router.get("/", getAllKategori);
router.post("/", verifyToken, verifyAdmin, createKategori);
router.put("/:id", verifyToken, verifyAdmin, updateKategori);
router.delete("/:id", verifyToken, verifyAdmin, deleteKategori);

export default router;
