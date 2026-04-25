import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Expectation } from './models/expectation.model';
import { ExpectationController } from './expectation.controller';
import { ExpectationService } from './expectation.service';
import { ExpectationRepository } from './repository/expectation.repository';

@Module({
    imports: [TypeOrmModule.forFeature([Expectation])],
    controllers: [ExpectationController],
    providers: [ExpectationRepository, ExpectationService],
})
export class ExpectationModule {}
