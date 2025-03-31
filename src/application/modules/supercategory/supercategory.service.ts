import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import type { User } from '../user/models/user.model';

import { Supercategory } from './models/supercategory.model';

@Injectable()
export class SupercategoryService {
    constructor(
        @InjectRepository(Supercategory)
        public readonly repository: Repository<Supercategory>,
    ) {}

    public async findAll() {
        return this.repository.find();
    }

    public async findByUser(user: User) {
        return this.repository.find({
            where: {
                categories: {
                    subcategories: { items: { user: { id: user.id } } },
                },
            },
        });
    }
}
