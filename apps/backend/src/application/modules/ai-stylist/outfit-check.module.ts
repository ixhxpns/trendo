import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { User } from '../user/models/user.model';

import { OutfitCheck } from './models/outfit-check.model';
import { OutfitCheckService } from './outfit-check.service';
import { OutfitCheckRepository } from './repository/outfit-check.repository';
import { OutfitCheckController } from './outfit-check.controller';

@Module({
    imports: [TypeOrmModule.forFeature([OutfitCheck, User])],
    controllers: [OutfitCheckController],
    providers: [OutfitCheckRepository, OutfitCheckService],
})
export class OutfitCheckModule {}
