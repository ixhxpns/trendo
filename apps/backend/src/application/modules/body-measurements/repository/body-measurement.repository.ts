import type { FindOneOptions } from 'typeorm';
import { Repository } from 'typeorm';
import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { AmqpConnection } from '@golevelup/nestjs-rabbitmq';

import { BodyMeasurement } from '../models/body-measurement.model';
import type { User } from '../../user/models/user.model';
import type { CreateBodyMeasurementDto } from '../dtos/create-body-measurement.dto';
import type { UpdateBodyMeasurementDto } from '../dtos/update-body-measurement.dto';

@Injectable()
export class BodyMeasurementRepository {
    constructor(
        @InjectRepository(BodyMeasurement)
        public readonly repository: Repository<BodyMeasurement>,
        private readonly amqp: AmqpConnection,
    ) {}

    findOneById(id: number): Promise<BodyMeasurement> {
        return this.findOne({ where: { id } });
    }

    findOneByUser(user: User): Promise<BodyMeasurement> {
        return this.findOne({ where: { user } });
    }

    findOne(
        options?: FindOneOptions<BodyMeasurement>,
    ): Promise<BodyMeasurement> {
        return this.repository.findOne(options);
    }

    findAll(): Promise<BodyMeasurement[]> {
        return this.repository.find();
    }

    async createAndSave(
        options: CreateBodyMeasurementDto,
        user: User,
    ): Promise<BodyMeasurement> {
        const { chest, height, hips, shoeSize, waist, weight } = options;
        const bodyMeasurement = this.repository.create({
            chest,
            height,
            hips,
            shoeSize,
            waist,
            weight,
            user,
        });
        await this.repository.save(bodyMeasurement);

        return bodyMeasurement;
    }

    async update(
        options: UpdateBodyMeasurementDto,
        user: User,
    ): Promise<BodyMeasurement> {
        const bodyMeasurement = await this.findOneByUser(user);

        if (!bodyMeasurement) {
            return this.createAndSave(options, user);
        }

        Object.assign(bodyMeasurement, options);

        await this.repository.save(bodyMeasurement);

        return bodyMeasurement;
    }
}
