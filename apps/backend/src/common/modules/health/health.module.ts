import { Module } from '@nestjs/common';
import { TerminusModule } from '@nestjs/terminus';

import { HealthController } from './health.controller';
import { RabbitMQHealthIndicator } from './indicators/rabbit.indicator';

@Module({
    imports: [TerminusModule],
    controllers: [HealthController],
    providers: [RabbitMQHealthIndicator],
})
export class HealthModule {}
