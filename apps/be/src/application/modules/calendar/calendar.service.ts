import {
    BadRequestException,
    Injectable,
    NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import type { SelectQueryBuilder } from 'typeorm';
import { Repository } from 'typeorm';

import type { User } from '../user/models/user.model';
import { WearsService } from '../wear/wear.service';

import { Calendar } from './models/calendar.model';
import type { CreateCalendarDto } from './dtos/create.calendar.dto';
import type { UpdateCalendarDto } from './dtos/update.calendar.dto';
import type { CalendarFilterDto } from './dtos/filter.calendar.dto';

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

    async findAll(
        user: User,
        filters?: CalendarFilterDto,
    ): Promise<Calendar[]> {
        const qb = this.calendarRepository
            .createQueryBuilder('calendar')
            .leftJoinAndSelect('calendar.outfit', 'outfit')
            .leftJoinAndSelect('calendar.occasion', 'occasion')
            .where('calendar.user_id = :userId', { userId: user.id });

        const filteredQb = this.createDateFilter(
            qb,
            filters?.from,
            filters?.to,
        );

        return filteredQb.getMany();
    }

    async findOne(id: number, user: User): Promise<Calendar | null> {
        const calendarItem = await this.calendarRepository.findOne({
            where: { id, user: { id: user.id } },
            relations: ['outfit', 'occasion'],
        });

        if (!calendarItem) {
            throw new NotFoundException('Calendar item not found');
        }

        return calendarItem;
    }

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

    createDateFilter(
        qb: SelectQueryBuilder<Calendar>,
        from?: number,
        to?: number,
    ) {
        if (from && to) {
            if (from > to) {
                throw new BadRequestException(
                    "'from' cannot be greater than 'to'",
                );
            }

            qb.andWhere('calendar.wearAt BETWEEN :from AND :to', {
                from: new Date(from),
                to: new Date(to),
            });
        } else if (from) {
            qb.andWhere('calendar.wearAt > :from', {
                from: new Date(from),
            });
        } else if (to) {
            qb.andWhere('calendar.wearAt < :to', {
                to: new Date(to),
            });
        }

        return qb;
    }
}
