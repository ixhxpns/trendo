import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import type { CorsOptions } from '@nestjs/common/interfaces/external/cors-options.interface';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { ExpressAdapter } from '@nestjs/platform-express';
import { WINSTON_MODULE_NEST_PROVIDER } from 'nest-winston';

import { AppModule } from './application/app.module';

/**
 * Parse CORS_ORIGIN env (comma-separated). Empty/missing returns false
 * which disables CORS entirely (mobile-only deploys are fine; web
 * clients must be explicitly allowlisted via CORS_ORIGIN).
 *
 * Issue: #8
 */
function parseCorsOptions(): CorsOptions | false {
    const raw = process.env.CORS_ORIGIN;
    if (!raw) return false;

    const origins = raw
        .split(',')
        .map((s) => s.trim())
        .filter(Boolean);

    if (origins.length === 0) return false;

    return {
        origin: origins,
        credentials: true,
        methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
        allowedHeaders: ['Content-Type', 'Authorization', 'Accept-Language'],
    };
}

/** bootstrap application */
async function bootstrap() {
    const app = await NestFactory.create<NestExpressApplication>(
        AppModule,
        new ExpressAdapter(),
        { cors: parseCorsOptions() },
    );

    app.useGlobalPipes(
        new ValidationPipe({ transform: true, forbidUnknownValues: true }),
    );

    app.useLogger(app.get(WINSTON_MODULE_NEST_PROVIDER));

    await app.listen(process.env.APP_PORT || 3000);
}

void bootstrap();
