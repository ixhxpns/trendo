import { Injectable } from '@nestjs/common';

import type { User } from '../user/models/user.model';

import { WishlistRepository } from './repositories/wishlist.repository';
import type { Wishlist } from './models/wishlist.model';
import type { CreateWishlistDto } from './dtos/create.wishlist.dto';

@Injectable()
export class WishlistService {
    constructor(private readonly repository: WishlistRepository) {}

    async create(dto: CreateWishlistDto, user: User): Promise<Wishlist> {
        return this.repository.addAndSave(dto, user);
    }

    async findAll(user: User): Promise<Wishlist[]> {
        return this.repository.findAll(user);
    }

    async delete(id: number): Promise<void> {
        await this.repository.deleteWishlistItem(id);
    }
}
