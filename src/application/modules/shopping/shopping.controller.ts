import { Controller, Get, Query, Body, UseGuards } from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { AllowChild } from '@/common/decorators/allow-child.decorator';
// example use subscription
import { SubscriptionCheck } from '@/common/decorators/subscription-check.decorator';
import { SubscriptionCheckGuard } from '@/common/guards/subscription-check.guard';

import { ShoppingService } from './shopping.service';
import { GetShoppingDto } from './dtos/get.shopping.dto';
import type { IShoppingResponse } from './dtos/get.shopping.dto';

@AllowChild()
@ApiTags('Shopping')
@Controller('shopping')
@UseGuards(SubscriptionCheckGuard)
export class ShoppingController {
    constructor(private readonly shoppingService: ShoppingService) {}

    @Get('products')
    @ApiOkResponse({ type: Body })
    async products(@Query() query: GetShoppingDto): Promise<IShoppingResponse> {
        return this.shoppingService.getProducts(query);
    }

    // example use Pro or Premium subscription
    @Get('products/pro')
    @SubscriptionCheck(['Pro', 'Premium'])
    @ApiOkResponse()
    getData() {
        return 'You have access to use this resource';
    }
}
