import { Controller, Get, Query, Body } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { ShoppingService } from './shopping.service';
import { GetShoppingDto } from './dtos/get.shopping.dto';
import type { IShoppingResponse } from './dtos/get.shopping.dto';

@ApiTags('Shopping')
@Controller('shopping')
export class ShoppingController {
    constructor(private readonly shoppingService: ShoppingService) {}

    @Get('products')
    @ApiOkResponse({ type: Body })
    async products(@Query() query: GetShoppingDto): Promise<IShoppingResponse> {
        return this.shoppingService.getProducts(query);
    }
}
