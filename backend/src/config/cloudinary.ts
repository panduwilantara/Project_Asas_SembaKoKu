import { v2 as cloudinary } from "cloudinary";
import { CloudinaryStorage } from "multer-storage-cloudinary";
import multer from "multer";

cloudinary.config({
  cloud_name: "tdperq0m",
  api_key: "416697328319874",
  api_secret: "Kgm77OPmgf6ojfhR-V8SQgWKOK8",
});

const storage = new CloudinaryStorage({
  cloudinary: cloudinary,
  params: {
    folder: "sembakoku",
    allowed_formats: ["jpg", "jpeg", "png"],
  } as any,
});

export const upload = multer({
  storage: storage,
  limits: { fileSize: 2 * 1024 * 1024 },
});

export default cloudinary;
