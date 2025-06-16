import {
    Controller,
    Get,
    Body,
    Post,
    Delete,
    Param,
    ParseIntPipe,
    HttpCode,
    HttpStatus,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';

import { User } from '../user/models/user.model';

import { Wishlist } from './models/wishlist.model';
import { WishlistService } from './wishlist.service';
import { CreateWishlistDto } from './dtos/create.wishlist.dto';

@ApiTags('Wishlist')
@Controller('wishlist')
export class WishlistController {
    constructor(private readonly wishlistService: WishlistService) {}

    @Post('add')
    @ApiOkResponse({ type: Wishlist })
    @HttpCode(HttpStatus.OK)
    async create(
        @Body() createWishlistDto: CreateWishlistDto,
        @HttpUser() user: User,
    ): Promise<Wishlist> {
        return this.wishlistService.create(createWishlistDto, user);
    }

    @Get('products')
    @ApiOkResponse({ type: Body })
    async findAll(@HttpUser() user: User): Promise<Wishlist[]> {
        return this.wishlistService.findAll(user);
    }

    @Delete(':id')
    @ApiOkResponse({ type: Wishlist })
    @HttpCode(HttpStatus.OK)
    async delete(@Param('id', ParseIntPipe) id: number): Promise<void> {
        return this.wishlistService.delete(id);
    }
}
