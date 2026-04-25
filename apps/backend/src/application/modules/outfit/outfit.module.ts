import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { User } from '../user/models/user.model';

import { Outfit } from './models/outfit.model';
import { OutfitController } from './outfit.controller';
import { OutfitService } from './outfit.service';
import { OutfitRepository } from './repository/outfit.repository';
import { OutfitRequests } from './rabbits/outfit.requests';

@Module({
    imports: [TypeOrmModule.forFeature([Outfit, User])],
    controllers: [OutfitController],
    providers: [OutfitRepository, OutfitRequests, OutfitService],
})
export class OutfitModule {}
