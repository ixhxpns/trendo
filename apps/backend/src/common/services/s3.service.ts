import { Injectable } from '@nestjs/common';
import { HttpService } from '@nestjs/axios';
import { firstValueFrom } from 'rxjs';
import type { PutObjectCommandInput } from '@aws-sdk/client-s3';
import {
    DeleteObjectCommand,
    PutObjectCommand,
    S3Client,
} from '@aws-sdk/client-s3';
import type { Sharp } from 'sharp';
import sharp from 'sharp';

import { AppConfigService } from './app-config.service';

@Injectable()
export class FileService {
    public readonly s3: S3Client;

    public readonly bucket: string;

    constructor(
        private readonly config: AppConfigService,
        private readonly http: HttpService,
    ) {
        this.s3 = new S3Client({
            credentials: {
                accessKeyId: this.config.awsConfig.accessKeyId,
                secretAccessKey: this.config.awsConfig.secretAccessKey,
            },
            region: this.config.awsConfig.region || 'us-east-1',
            endpoint: this.config.awsConfig.endpoint,
            forcePathStyle: true,
        });

        this.bucket = this.config.awsConfig.bucket;
    }

    async downloadImageFromUrl(imageUrl: string): Promise<Buffer> {
        const response = await firstValueFrom(
            this.http.get(imageUrl, {
                responseType: 'arraybuffer',
            }),
        );

        return Buffer.from(response.data as ArrayBuffer);
    }

    async uploadImage(
        input: Express.Multer.File | Buffer,
        folder: string,
        userId: number,
        temporary = false,
        sizeOptions?: { width: number; height: number },
        filename?: string,
    ): Promise<string> {
        const buffer = Buffer.isBuffer(input) ? input : input.buffer;
        const mimetype = Buffer.isBuffer(input) ? 'image/jpeg' : input.mimetype;
        const originalname = filename || `image_${Date.now()}.jpg`;
        const width = sizeOptions?.width ? sizeOptions.width : undefined;
        const height = sizeOptions?.height ? sizeOptions.height : undefined;

        const transformer: Sharp = sharp(buffer)
            .resize(width, height, {
                fit: 'inside',
                //withoutEnlargement: true,
            })
            .flatten({ background: { r: 255, g: 255, b: 255 } })
            .jpeg({ quality: 100 });

        const resizedBuffer = await transformer.toBuffer();

        const fileKey = `users/${userId}/${folder}/${Date.now()}_${originalname}`;
        const fileUrl = await this.uploadFile(
            fileKey,
            resizedBuffer,
            mimetype,
            temporary,
        );

        return fileUrl;
    }

    async uploadBase64Image(
        base64String: string,
        folder: string,
        userId: number,
        temporary = false,
        sizeOptions?: { width: number; height: number },
        filename?: string,
    ): Promise<string> {
        // prepare string base64
        const matches = base64String.match(/^data:(.+);base64,(.*)$/);
        // const mimeType = matches ? matches[1] : 'image/jpeg';
        const base64Data = matches ? matches[2] : base64String;

        //  base64 to Buffer
        const buffer = Buffer.from(base64Data, 'base64');

        const imageUrl = await this.uploadImage(
            buffer,
            folder,
            userId,
            temporary,
            sizeOptions,
            filename,
        );

        return imageUrl;
    }

    async uploadImage512x512(
        input: Express.Multer.File | Buffer,
        folder: string,
        userId: number,
        temporary = false,
        filename?: string,
    ) {
        const res = await this.uploadImage(
            input,
            folder,
            userId,
            temporary,
            { width: 512, height: 512 },
            filename,
        );

        return res;
    }

    async deleteOldImage(imageUrl: string): Promise<void> {
        const imageUrlObj = new URL(imageUrl);
        const key = imageUrlObj.pathname.split(this.config.awsConfig.bucket)[1];

        await this.deleteObject(this.bucket, key);
    }

    async uploadFile(
        Key: string,
        Body: Buffer,
        ContentType: string,
        temporary = false,
        Bucket?: string,
    ): Promise<string> {
        const params: PutObjectCommandInput = {
            Bucket: Bucket ?? this.bucket,
            Key,
            Body,
            ContentType,
            Tagging: `temporary=${temporary}`,
        };

        const command = new PutObjectCommand(params);

        await this.s3.send(command);

        return `${this.config.awsConfig.endpoint}${this.bucket}/${Key}`;
    }

    async deleteObject(bucket: string, key: string): Promise<void> {
        await this.s3.send(
            new DeleteObjectCommand({ Bucket: bucket, Key: key }),
        );
    }
}
