import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { AestheticRepository } from './repository/aesthetic.repository';
import { AestheticController } from './aesthetic.controller';
import { AestheticService } from './aesthetic.service';
import { Aesthetic } from './models/aesthetic.model';

@Module({
    imports: [TypeOrmModule.forFeature([Aesthetic])],
    controllers: [AestheticController],
    providers: [AestheticRepository, AestheticService],
})
export class AestheticModule {}
