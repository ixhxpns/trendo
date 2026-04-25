import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { ItemWear } from '../wear/models/item-wears.model';
import { Item } from '../item/models/item.model';
import { Calendar } from '../calendar/models/calendar.model';

import { StatisticsService } from './statistics.service';
import { StatisticsController } from './statistics.controller';

@Module({
    imports: [TypeOrmModule.forFeature([ItemWear, Item, Calendar])],
    providers: [StatisticsService],
    controllers: [StatisticsController],
})
export class StatisticsModule {}
