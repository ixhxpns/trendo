import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { BodyMeasurement } from './models/body-measurement.model';
import { BodyMeasurementController } from './body-measurement.controller';
import { BodyMeasurementService } from './body-measurement.service';
import { BodyMeasurementRepository } from './repository/body-measurement.repository';

@Module({
    imports: [TypeOrmModule.forFeature([BodyMeasurement])],
    controllers: [BodyMeasurementController],
    providers: [BodyMeasurementRepository, BodyMeasurementService],
})
export class BodyMeasurementModule {}
