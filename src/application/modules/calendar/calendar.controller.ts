import {
    Body,
    Controller,
    Delete,
    Get,
    HttpCode,
    HttpStatus,
    Param,
    ParseIntPipe,
    Post,
    Query,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { AllowChild } from '@/common/decorators/allow-child.decorator';

import { User } from '../user/models/user.model';

import { CalendarService } from './calendar.service';
import { CreateCalendarDto } from './dtos/create.calendar.dto';
import { UpdateCalendarDto } from './dtos/update.calendar.dto';
import { Calendar } from './models/calendar.model';
import { CalendarFilterDto } from './dtos/filter.calendar.dto';

@AllowChild()
@ApiTags('Calendar')
@Controller('calendar')
export class CalendarController {
    constructor(private readonly calendarService: CalendarService) {}

    @Post()
    @ApiOkResponse({ type: Calendar })
    @HttpCode(HttpStatus.OK)
    async create(
        @Body() createCalendarDto: CreateCalendarDto,
        @HttpUser() user: User,
    ): Promise<Calendar> {
        return this.calendarService.create(createCalendarDto, user);
    }

    @Get()
    @ApiOkResponse({ type: Calendar })
    @HttpCode(HttpStatus.OK)
    async findAll(
        @HttpUser() user: User,
        @Query() filters: CalendarFilterDto = {},
    ): Promise<Calendar[]> {
        return this.calendarService.findAll(user, filters);
    }

    @Get(':id')
    @ApiOkResponse({ type: Calendar })
    @HttpCode(HttpStatus.OK)
    async findOne(
        @HttpUser() user: User,
        @Param('id', ParseIntPipe) id: number,
    ): Promise<Calendar | null> {
        return this.calendarService.findOne(id, user);
    }

    @Post(':id')
    @ApiOkResponse({ type: Calendar })
    @HttpCode(HttpStatus.OK)
    async update(
        @HttpUser() user: User,
        @Param('id', ParseIntPipe) id: number,
        @Body() updateCalendarDto: UpdateCalendarDto,
    ): Promise<Calendar> {
        return this.calendarService.update(id, updateCalendarDto, user);
    }

    @Delete(':id')
    @ApiOkResponse({ type: Calendar })
    @HttpCode(HttpStatus.OK)
    async delete(
        @HttpUser() user: User,
        @Param('id', ParseIntPipe) id: number,
    ): Promise<void> {
        return this.calendarService.delete(id, user);
    }
}
