import type { MulterOptions } from '@nestjs/platform-express/multer/interfaces/multer-options.interface';

export const multerOptions: MulterOptions = {
    limits: {
        fileSize: 5 * 1024 * 1024, //5 MB
    },
    fileFilter: (req, file, cb) => {
        if (!/\/(jpg|jpeg|png)$/.test(file.mimetype)) {
            return cb(new Error('Only JPG, JPEG or PNG allowed!'), false);
        }

        cb(undefined, true);
    },
};
