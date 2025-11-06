import { readFileSync } from 'fs';
// eslint-disable-next-line unicorn/import-style
import { join } from 'path';

import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { TypeOrmModuleOptions } from '@nestjs/typeorm';
import { isNil } from 'lodash';
import { SnakeNamingStrategy } from 'typeorm-naming-strategies';
import type { RabbitMQConfig } from '@golevelup/nestjs-rabbitmq';
import type Bull from 'bullmq';
import type { RedisModuleOptions } from '@nestjs-modules/ioredis';
import type { MailerOptions } from '@nestjs-modules/mailer';
import { HandlebarsAdapter } from '@nestjs-modules/mailer/dist/adapters/handlebars.adapter';

import { RabbitExchanges } from '../enums';

@Injectable()
export class AppConfigService {
    constructor(private readonly service: ConfigService) {}

    private get(key: string): string {
        const value = this.service.get<string>(key);

        if (isNil(value)) {
            throw new TypeError(key + ' environment variable does not set');
        }

        return value;
    }

    private getNumber(key: string): number {
        const value = this.get(key);

        try {
            return Number(value);
        } catch {
            throw new Error(key + ' environment variable is not a number');
        }
    }

    private getBoolean(key: string): boolean {
        const value = this.get(key);

        try {
            return value === 'true';
        } catch {
            throw new Error(key + ' env var is not a boolean');
        }
    }

    private getString(key: string): string {
        const value = this.get(key);

        return value.replace(/\\n/g, '\n');
    }

    get nodeEnv(): string {
        return this.getString('NODE_ENV');
    }

    get isDevelopment(): boolean {
        return this.nodeEnv === 'development';
    }

    get isProduction(): boolean {
        return this.nodeEnv === 'production';
    }

    get isTest(): boolean {
        return this.nodeEnv === 'test';
    }

    get appConfig() {
        return {
            name: this.getString('APP_NAME'),
            port: this.getNumber('APP_PORT'),
            host: this.getString('APP_HOST'),
            front: this.getString('APP_FRONT'),
        };
    }

    // Modules methods:
    get postgresConfig(): TypeOrmModuleOptions {
        const entities = [__dirname + '/../../**/*.model{.ts,.js}'];
        // const subscribers = [__dirname + '/../../**/*.subscriber{.ts,.js}'];
        const migrations = [
            __dirname + '/../../database/migrations/*{.ts,.js}',
        ];
        const isSslEnabled = this.getBoolean('DB_SSL');

        return {
            entities,
            migrations,
            // subscribers,
            keepConnectionAlive: !this.isTest,
            dropSchema: this.isTest,
            type: 'postgres',
            name: 'default',
            host: this.getString('DB_HOST'),
            port: this.getNumber('DB_PORT'),
            username: this.getString('DB_USERNAME'),
            password: this.getString('DB_PASSWORD'),
            database: this.getString('DB_DATABASE'),
            migrationsRun: true,
            ssl: isSslEnabled
                ? {
                      ca: readFileSync(
                          join(__dirname, '../../certs/global-bundle.pem'),
                      ).toString(),
                      rejectUnauthorized: true,
                  }
                : false,
            logging: this.getBoolean('ENABLE_ORM_LOGS'),
            namingStrategy: new SnakeNamingStrategy(),
        };
    }

    get jwtConfig(): {
        secret: string;
        expiresIn: string;
        refreshExpiresIn: string;
    } {
        return {
            secret: this.getString('JWT_SECRET'),
            expiresIn: this.getString('JWT_EXPIRES_IN'),
            refreshExpiresIn: this.getString('JWT_REFRESH_EXPIRES_IN'),
        };
    }

    get googleServiceAccountConfig(): {
        serviceEmail: string;
        privateKey: string;
    } {
        return {
            serviceEmail: this.getString('GOOGLE_SERVICE_ACCOUNT_EMAIL'),
            privateKey: this.getString('GOOGLE_SERVICE_ACCOUNT_PRIVATE_KEY'),
        };
    }

    get appleServiceAccountConfig(): {
        appleProdUrl: string;
        appleSandboxUrl: string;
        sharedSecret: string;
    } {
        return {
            appleProdUrl: this.getString('APPLE_PROD_URL'),
            appleSandboxUrl: this.getString('APPLE_SANDBOX_URL'),
            sharedSecret: this.getString('APPLE_SPECIFIC_SHARED_SECRET'),
        };
    }

    get googleOAuthConfig(): {
        clientId: string;
        secret: string;
        callbackUrl: string;
    } {
        return {
            clientId: this.getString('GOOGLE_CLIENT_ID'),
            secret: this.getString('GOOGLE_CLIENT_SECRET'),
            callbackUrl: this.getString('GOOGLE_CALLBACK_URL'),
        };
    }

    get appleAuthConfig(): {
        clientId: string;
        teamId: string;
        keyId: string;
        privateKey: string;
    } {
        return {
            clientId: this.getString('APPLE_CLIENT_ID'),
            teamId: this.getString('APPLE_TEAM_ID'),
            keyId: this.getString('APPLE_KEY_ID'),
            privateKey: this.getString('APPLE_PRIVATE_KEY'),
        };
    }

    get mailConfig(): MailerOptions {
        return {
            transport: {
                host: this.getString('SMTP_HOST'),
                port: this.getNumber('SMTP_PORT'),
                secure: this.getBoolean('SMTP_SECURE'),
                auth: {
                    user: this.getString('SMTP_USER'),
                    pass: this.getString('SMTP_PASS'),
                },
                connectionTimeout: 10_000,
                greetingTimeout: 10_000,
                socketTimeout: 10_000,
                // debug: true,
                // logger: true,
            },
            defaults: {
                from: this.getString('SMTP_FROM'),
            },
            template: {
                dir: __dirname + '/../../../templates',
                adapter: new HandlebarsAdapter(),
                options: {
                    strict: true,
                },
            },
        };
    }

    get amqpConfig(): RabbitMQConfig {
        const secure = this.getBoolean('AMQP_SECURE') ? 'amqps' : 'amqp';
        const user = this.getString('AMQP_USER');
        const pass = this.getString('AMQP_PASS');
        const host = this.getString('AMQP_HOST');
        const port = this.getNumber('AMQP_PORT');
        const rawVhost = this.getString('AMQP_VHOST');
        const vhost = encodeURIComponent(rawVhost); // "/" → "%2F"

        return {
            uri: `${secure}://${user}:${pass}@${host}:${port}/${vhost}`,
            exchanges: [
                { name: RabbitExchanges.EVENTS, type: 'topic' },
                { name: RabbitExchanges.REQUESTS, type: 'direct' },
            ],
            connectionInitOptions: { wait: false },
            defaultRpcTimeout: 30_000,
        };
    }

    get redisConfig(): RedisModuleOptions {
        return {
            type: 'single',
            options: {
                host: this.getString('REDIS_HOST'),
                port: this.getNumber('REDIS_PORT'),
                password: this.getString('REDIS_PASSWORD'),
                keyPrefix: this.getString('REDIS_PREFIX'),
                tls: this.getBoolean('REDIS_TLS') ? {} : undefined,
            },
        };
    }

    get bullConfig(): Bull.QueueBaseOptions {
        return {
            connection: {
                host: this.getString('REDIS_HOST'),
                port: this.getNumber('REDIS_PORT'),
                password: this.getString('REDIS_PASSWORD') || undefined,
                tls: this.getBoolean('REDIS_TLS') ? {} : undefined,
            },
            prefix: this.getString('REDIS_PREFIX'),
        };
    }

    get awsConfig() {
        return {
            accessKeyId: this.getString('S3_ACCESS_KEY_ID'),
            secretAccessKey: this.getString('S3_SECRET_ACCESS_KEY'),
            region: this.getString('S3_REGION'),
            bucket: this.getString('S3_BUCKET'),
            endpoint: this.getString('S3_ENDPOINT'),
        };
    }

    get aiApiConfig() {
        return {
            recommendationUrl: this.getString('AI_RECOMMENDATION_URL'),
            recognitionUrl: this.getString('AI_RECOGNITION_URL'),
            outfitCheckRecommendationUrl: this.getString('AI_STYLIST_URL'),
            inspirationUrl: this.getString('AI_INSPIRATION_URL'),
            portretModelUrl: this.getString('AI_PORTRET_MODEL'),
        };
    }

    get bigDataCloudGeoApiConfig() {
        return {
            apiKey: this.getString('BIGDATACLOUD_API_KEY'),
            endpoint: this.getString('BIGDATACLOUD_ENDPOINT'),
        };
    }

    get weatherApiConfig() {
        return {
            apiKey: this.getString('WEATHERAPI_API_KEY'),
            endpoint: this.getString('WEATHERAPI_ENDPOINT'),
        };
    }

    get shoppingApiConfig() {
        return {
            apiKey: this.getString('SHOPPING_API_KEY'),
            endpoint: this.getString('SHOPPING_API_ENDPOINT'),
        };
    }
}
