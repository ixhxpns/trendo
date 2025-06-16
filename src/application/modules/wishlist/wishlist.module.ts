import { TypeOrmModule } from '@nestjs/typeorm';
import { Module } from '@nestjs/common';

import { WishlistService } from './wishlist.service';
import { WishlistController } from './wishlist.controller';
import { Wishlist } from './models/wishlist.model';
import { WishlistRepository } from './repositories/wishlist.repository';

@Module({
    imports: [TypeOrmModule.forFeature([Wishlist])],
    providers: [WishlistService, WishlistRepository],
    controllers: [WishlistController],
    exports: [WishlistService],
})
export class WishlistModule {}
