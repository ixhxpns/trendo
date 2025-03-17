import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { OutfitModule } from '../outfit/outfit.module';

import { CalendarController } from './calendar.controller';
import { CalendarService } from './calendar.service';
import { Calendar } from './models/calendar.model';

@Module({
    imports: [TypeOrmModule.forFeature([Calendar]), OutfitModule],
    controllers: [CalendarController],
    providers: [CalendarService],
})
export class CalendarModule {}
