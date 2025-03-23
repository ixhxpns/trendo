import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { CalendarController } from './calendar.controller';
import { CalendarService } from './calendar.service';
import { Calendar } from './models/calendar.model';

@Module({
    imports: [TypeOrmModule.forFeature([Calendar])],
    controllers: [CalendarController],
    providers: [CalendarService],
})
export class CalendarModule {}
