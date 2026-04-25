import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { ItemWear } from './models/item-wears.model';
import { OutfitWear } from './models/outfit-wears.model';
import { WearsController } from './wear.controller';
import { WearsService } from './wear.service';

@Module({
    imports: [TypeOrmModule.forFeature([ItemWear, OutfitWear])],
    controllers: [WearsController],
    providers: [WearsService],
    exports: [WearsService],
})
export class WearsModule {}
