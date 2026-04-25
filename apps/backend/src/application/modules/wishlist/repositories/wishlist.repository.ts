import { Repository } from 'typeorm';
import { Injectable, HttpException, HttpStatus } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';

import { Wishlist } from '../models/wishlist.model';
import type { User } from '../../user/models/user.model';
import type { CreateWishlistDto } from '../dtos/create.wishlist.dto';

@Injectable()
export class WishlistRepository {
    constructor(
        @InjectRepository(Wishlist)
        public readonly repository: Repository<Wishlist>,
    ) {}

    async findAll(user: User): Promise<Wishlist[]> {
        return this.repository.find({ where: { user: { id: user.id } } });
    }

    async deleteWishlistItem(id: number): Promise<Wishlist> {
        const wishlist = await this.repository.findOne({ where: { id } });

        if (!wishlist) {
            throw new HttpException(
                `Item with id ${id} not found`,
                HttpStatus.NOT_FOUND,
            );
        }

        return this.repository.remove(wishlist);
    }

    async addAndSave(dto: CreateWishlistDto, user: User): Promise<Wishlist> {
        const wishlist = this.repository.create({
            ...dto,
            user: { id: user.id },
        });

        const savedWishlist = await this.repository.save(wishlist);

        return savedWishlist;
    }
}
