import { ValidationPipe } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { ExpressAdapter } from '@nestjs/platform-express';
import { WINSTON_MODULE_NEST_PROVIDER } from 'nest-winston';

import { AppModule } from './application/app.module';

/** bootstrap application */
async function bootstrap() {
    const app = await NestFactory.create<NestExpressApplication>(
        AppModule,
        new ExpressAdapter(),
        { cors: true },
    );

    app.useGlobalPipes(
        new ValidationPipe({ transform: true, forbidUnknownValues: true }),
    );

    app.useLogger(app.get(WINSTON_MODULE_NEST_PROVIDER));

    await app.listen(process.env.APP_PORT || 3000);
}

void bootstrap();
