import { RabbitMQModule } from '@golevelup/nestjs-rabbitmq';
import { HttpModule } from '@nestjs/axios';
import type { Provider } from '@nestjs/common';
import { Global, Module, CacheModule } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { APP_FILTER, APP_GUARD, APP_INTERCEPTOR } from '@nestjs/core';
import { JwtModule } from '@nestjs/jwt';
import { TypeOrmModule } from '@nestjs/typeorm';
import { transports, format } from 'winston';
import {
    utilities as nestWinstonModuleUtilities,
    WinstonModule,
} from 'nest-winston';
import { PrometheusModule } from '@willsoto/nestjs-prometheus';
import { BullModule } from '@nestjs/bullmq';
import { BullBoardModule } from '@bull-board/nestjs';
import { ExpressAdapter } from '@bull-board/express';
import { RedisModule } from '@nestjs-modules/ioredis';

import { Subscription } from '../application/modules/subscription/models/subscription.model';

import { HttpExceptionFilter } from './filters/http-exception.filter';
import { AuthGuard } from './guards';
import { HttpResponseInterceptor } from './interceptors';
import { HttpSerializerInterceptor } from './interceptors/http-serializer.interceptor';
import { HealthModule } from './modules/health/health.module';
import { AppConfigService } from './services/app-config.service';
import { JwtService } from './services/jwt.service';
import { RedisCacheService } from './services/redis-cache.service';
import { HttpService } from './services/http.service';
import { LockerInterceptor } from './interceptors/locker.interceptor';
import { LockService } from './services/lock.service';
import { FileService } from './services/s3.service';
import { SubscriptionCheckGuard } from './guards/subscription-check.guard';
import { DailyFeatureUsage } from './models/daily-feature-usage.model';
import { DailyFeatureUsageService } from './services/daily-feature-usage.service';

const interceptors: Provider[] = [
    {
        provide: APP_INTERCEPTOR,
        useClass: HttpResponseInterceptor,
    },
    {
        provide: APP_INTERCEPTOR,
        useClass: HttpSerializerInterceptor,
    },
    {
        provide: APP_INTERCEPTOR,
        useClass: LockerInterceptor,
    },
];

const guards: Provider[] = [
    {
        provide: APP_GUARD,
        useClass: AuthGuard,
    },
    {
        provide: APP_GUARD,
        useClass: SubscriptionCheckGuard,
    },
];

const filters: Provider[] = [
    {
        provide: APP_FILTER,
        useClass: HttpExceptionFilter,
    },
];

@Global()
@Module({
    imports: [
        // Modules
        JwtModule,
        HealthModule,

        // Packages
        HttpModule,
        CacheModule.register({
            isGlobal: true,
            ttl: 60,
        }),
        ConfigModule.forRoot({
            isGlobal: true,
            envFilePath: '.env',
        }),
        RabbitMQModule.forRootAsync(RabbitMQModule, {
            imports: [CommonModule],
            useFactory: (config: AppConfigService) => config.amqpConfig,
            inject: [AppConfigService],
        }),
        TypeOrmModule.forRootAsync({
            imports: [CommonModule],
            useFactory: (config: AppConfigService) => config.postgresConfig,
            inject: [AppConfigService],
        }),
        TypeOrmModule.forFeature([Subscription, DailyFeatureUsage]),
        RedisModule.forRootAsync({
            imports: [CommonModule],
            useFactory: (configService: AppConfigService) =>
                configService.redisConfig,
            inject: [AppConfigService],
        }),
        BullModule.forRootAsync({
            imports: [CommonModule],
            useFactory: (config: AppConfigService) => config.bullConfig,
            inject: [AppConfigService],
        }),
        BullBoardModule.forRoot({
            route: '/bull-board',
            adapter: ExpressAdapter,
        }),

        WinstonModule.forRootAsync({
            imports: [CommonModule],
            useFactory: () => ({
                transports: [
                    new transports.Console({
                        format: format.combine(
                            format.colorize(),
                            format.timestamp(),
                            format.ms(),
                            nestWinstonModuleUtilities.format.nestLike('Gem'),
                        ),
                    }),
                ],
            }),
            inject: [AppConfigService],
        }),
        PrometheusModule.register(),
    ],
    providers: [
        AppConfigService,
        JwtService,
        RedisCacheService,
        HttpService,
        LockService,
        FileService,
        DailyFeatureUsageService,

        ...interceptors,
        ...guards,
        ...filters,
    ],
    exports: [
        // Modules
        RabbitMQModule,
        TypeOrmModule,
        ConfigModule,
        HttpModule,
        FileService,

        // Services
        AppConfigService,
        JwtService,
        RedisCacheService,
        HttpService,
        LockService,
        DailyFeatureUsageService,
    ],
})
export class CommonModule {}
