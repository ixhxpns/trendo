import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Outfit } from './models/outfit.model';
import { OutfitController } from './outfit.controller';
import { OutfitService } from './outfit.service';
import { OutfitRepository } from './repository/outfit.repository';

@Module({
    imports: [TypeOrmModule.forFeature([Outfit])],
    controllers: [OutfitController],
    providers: [OutfitRepository, OutfitService],
})
export class OutfitModule {}
