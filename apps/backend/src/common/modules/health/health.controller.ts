import { Controller, Get, HttpCode, HttpStatus } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';
import {
    HealthCheck,
    HealthCheckService,
    TypeOrmHealthIndicator,
} from '@nestjs/terminus';

import { AllowUnauthorized } from '@/common/decorators';

import { RabbitMQHealthIndicator } from './indicators/rabbit.indicator';

@ApiTags('Health')
@Controller('health')
export class HealthController {
    constructor(
        private readonly health: HealthCheckService,
        private readonly db: TypeOrmHealthIndicator,
        private readonly rabbit: RabbitMQHealthIndicator,
    ) {}

    @AllowUnauthorized()
    @Get()
    @HealthCheck()
    @ApiOkResponse({ description: 'Returns the current version of the API' })
    @HttpCode(HttpStatus.OK)
    check() {
        return this.health.check([
            async () => this.db.pingCheck('database'),
            () => this.rabbit.pingCheck(),
        ]);
    }
}
