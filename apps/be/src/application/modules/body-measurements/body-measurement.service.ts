import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';
import { Injectable } from '@nestjs/common';

import type { User } from '../user/models/user.model';

import { BodyMeasurementRepository } from './repository/body-measurement.repository';
import type { UpdateBodyMeasurementDto } from './dtos/update-body-measurement.dto';
import type { CreateBodyMeasurementDto } from './dtos/create-body-measurement.dto';

@Injectable()
export class BodyMeasurementService {
    constructor(
        private readonly amqp: AmqpConnection,
        private readonly bodyMeasurements: BodyMeasurementRepository,
    ) {}

    public async getMeasurements(user: User) {
        return this.bodyMeasurements.findOneByUser(user);
    }

    public async createMeasurements(dto: CreateBodyMeasurementDto, user: User) {
        return this.bodyMeasurements.createAndSave(dto, user);
    }

    public async updateMeasurements(dto: UpdateBodyMeasurementDto, user: User) {
        return this.bodyMeasurements.update(dto, user);
    }
}
