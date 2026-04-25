import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import type { User } from '../user/models/user.model';

import { Subcategory } from './models/subcategory.model';

@Injectable()
export class SubcategoryService {
    constructor(
        @InjectRepository(Subcategory)
        public readonly repository: Repository<Subcategory>,
    ) {}

    public async findAll() {
        return this.repository.find();
    }

    public async findOneByName(name: string) {
        return this.repository.findOne({
            where: { name },
            relations: { category: true },
        });
    }

    public async findByUser(user: User) {
        return this.repository.find({
            where: { items: { user: { id: user.id } } },
        });
    }
}
