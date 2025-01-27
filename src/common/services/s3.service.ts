import { Injectable } from '@nestjs/common';
import type { PutObjectCommandInput } from '@aws-sdk/client-s3';
import {
    DeleteObjectCommand,
    PutObjectCommand,
    S3Client,
} from '@aws-sdk/client-s3';

import { AppConfigService } from './app-config.service';

@Injectable()
export class FileService {
    public readonly s3: S3Client;

    public readonly bucket: string;

    constructor(private readonly config: AppConfigService) {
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

    async uploadImage(
        file: Express.Multer.File,
        folder: string,
        userId: number,
    ): Promise<string> {
        const fileKey = `users/${userId}/${folder}/${Date.now()}_${
            file.originalname
        }`;
        const fileUrl = await this.uploadFile(
            fileKey,
            file.buffer,
            file.mimetype,
        );

        return fileUrl;
    }

    async deleteOldProfileImage(profileImageUrl: string): Promise<void> {
        const imageUrl = new URL(profileImageUrl);
        const key = imageUrl.pathname.split(this.config.awsConfig.bucket)[1];

        await this.deleteObject(this.bucket, key);
    }

    async uploadFile(
        Key: string,
        Body: Buffer,
        ContentType: string,
        Bucket?: string,
    ): Promise<string> {
        const params: PutObjectCommandInput = {
            Bucket: Bucket ?? this.bucket,
            Key,
            Body,
            ContentType,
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
