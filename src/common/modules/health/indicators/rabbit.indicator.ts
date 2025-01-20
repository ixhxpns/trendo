import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';
import type { HealthIndicatorResult } from '@nestjs/terminus';
import { HealthCheckError, HealthIndicator } from '@nestjs/terminus';

@Injectable()
export class RabbitMQHealthIndicator extends HealthIndicator {
    constructor(private readonly amqp: AmqpConnection) {
        super();
    }

    pingCheck(): HealthIndicatorResult {
        if (!this.amqp.managedConnection) {
            // This should not be possible / highly unlikely
            throw new HealthCheckError(
                'RabbitMQ check failed',
                this.getStatus('rabbitmq', false, {
                    message: 'Not yet connected',
                }),
            );
        }

        if (this.amqp.managedConnection.isConnected()) {
            return this.getStatus('rabbitmq', true);
        }

        throw new HealthCheckError(
            'RabbitMQ check failed',
            this.getStatus('rabbitmq', false, { message: 'Not connected' }),
        );
    }
}
