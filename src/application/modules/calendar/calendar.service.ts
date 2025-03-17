import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import type { User } from '../user/models/user.model';
import { OutfitService } from '../outfit/outfit.service';
import type { Outfit } from '../outfit/models/outfit.model';

import { Calendar } from './models/calendar.model';
import type { CreateCalendarDto } from './dtos/create.calendar.dto';
import type { UpdateCalendarDto } from './dtos/update.calendar.dto';

@Injectable()
export class CalendarService {
    constructor(
        @InjectRepository(Calendar)
        private readonly calendarRepository: Repository<Calendar>,
        private readonly outfitService: OutfitService,
    ) {}

    async create(dto: CreateCalendarDto, user: User): Promise<Calendar> {
        if (!dto.outfitId) {
            const outfit: Outfit = await this.outfitService.getRecommendation(
                dto.occasionId,
                user,
            );
            dto.outfitId = outfit.id;
        }

        const calendar = this.calendarRepository.create(dto);

        return this.calendarRepository.save(calendar);
    }

    async findAll(): Promise<Calendar[]> {
        return this.calendarRepository.find({
            relations: ['outfit', 'occasion', 'user'],
        });
    }

    async findOne(id: number): Promise<Calendar | null> {
        return this.calendarRepository.findOne({
            where: { id },
            relations: ['outfit', 'occasion', 'user'],
        });
    }

    async update(id: number, dto: UpdateCalendarDto): Promise<Calendar> {
        await this.calendarRepository.update(id, dto);

        return this.findOne(id);
    }

    async delete(id: number): Promise<void> {
        await this.calendarRepository.delete(id);
    }
}
