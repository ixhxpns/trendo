import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import type { FindOptionsWhere } from 'typeorm';
import { MoreThan, Repository } from 'typeorm';

import type { User } from '../user/models/user.model';
import { WearsService } from '../wear/wear.service';

import { Calendar } from './models/calendar.model';
import type { CreateCalendarDto } from './dtos/create.calendar.dto';
import type { UpdateCalendarDto } from './dtos/update.calendar.dto';

@Injectable()
export class CalendarService {
    constructor(
        @InjectRepository(Calendar)
        private readonly calendarRepository: Repository<Calendar>,
        private readonly wearsService: WearsService,
    ) {}

    async create(dto: CreateCalendarDto, user: User): Promise<Calendar> {
        const calendar = this.calendarRepository.create({
            user: { id: user.id },
            outfit: { id: dto.outfitId },
            occasion: { id: dto.occasionId },
            wearAt: dto.wearAt,
        });

        const savedCalendar = await this.calendarRepository.save(calendar);

        await this.wearsService.markOutfitAsWorn(
            dto.outfitId,
            user,
            dto.wearAt,
            calendar.id,
        );

        return savedCalendar;
    }

    async findAll(user: User, filterDate?: number): Promise<Calendar[]> {
        const where: FindOptionsWhere<Calendar> = {};

        if (filterDate) {
            where.wearAt = MoreThan(new Date(filterDate));
        }

        where.user = { id: user.id };

        return this.calendarRepository.find({
            where,
            relations: ['outfit', 'occasion', 'user'],
        });
    }

    async findOne(id: number, user: User): Promise<Calendar | null> {
        const calendarItem = await this.calendarRepository.findOne({
            where: { id, user: { id: user.id } },
            relations: ['outfit', 'occasion', 'user'],
        });

        if (!calendarItem) {
            throw new NotFoundException('Calendar item not found');
        }

        return calendarItem;
    }

    // async update(
    //     id: number,
    //     dto: UpdateCalendarDto,
    //     user: User,
    // ): Promise<Calendar> {
    //     const calendarItem = await this.findOne(id, user);
    //     Object.assign(calendarItem, dto);

    //     return this.calendarRepository.save(calendarItem);
    // }

    async update(
        id: number,
        dto: UpdateCalendarDto,
        user: User,
    ): Promise<Calendar> {
        const calendar = await this.findOne(id, user);

        if (calendar.outfit.id !== dto.outfitId) {
            await this.wearsService.deleteWearsForCalendar(calendar.id);
            calendar.outfit.id = dto.outfitId;

            await this.wearsService.markOutfitAsWorn(
                dto.outfitId,
                user,
                dto.wearAt,
                calendar.id,
            );
        }

        Object.assign(calendar, dto);

        const updatedCalendar = await this.calendarRepository.save(calendar);

        return updatedCalendar;
    }

    async delete(id: number, user: User): Promise<void> {
        const calendarItem = await this.findOne(id, user);

        await this.calendarRepository.remove(calendarItem);
    }
}
