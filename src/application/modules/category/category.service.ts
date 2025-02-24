import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import type { User } from '../user/models/user.model';

import { Category } from './models/category.model';

@Injectable()
export class CategoryService {
    constructor(
        @InjectRepository(Category)
        public readonly repository: Repository<Category>,
    ) {}

    public async findAll() {
        return this.repository.find();
    }

    public async findByUser(user: User) {
        return this.repository.find({
            where: { subcategories: { items: { user: { id: user.id } } } },
        });
    }
}
