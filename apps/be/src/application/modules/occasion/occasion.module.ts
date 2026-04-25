import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Occasion } from './models/occasion.model';
import { OccasionController } from './occasion.controller';
import { OccasionRepository } from './repository/occasion.repository';
import { OccasionService } from './occasion.service';
import { OccasionRequests } from './rabbits/occasion.requests';

@Module({
    imports: [TypeOrmModule.forFeature([Occasion])],
    controllers: [OccasionController],
    providers: [OccasionRepository, OccasionService, OccasionRequests],
})
export class OccasionModule {}
