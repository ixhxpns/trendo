import {
    Body,
    Controller,
    Delete,
    HttpCode,
    HttpStatus,
    Param,
    ParseIntPipe,
    Post,
} from '@nestjs/common';
import { ApiOkResponse, ApiTags } from '@nestjs/swagger';

import { HttpUser } from '@/common';
import { ProtectChild } from '@/common/decorators/protect-child.decorator';

import { User } from '../user/models/user.model';

import { SubscriptionService } from './subscription.service';
import { CreateSubscriptionDto } from './dtos/create.subscription.dto';
import { UpdateSubscriptionDto } from './dtos/update.subscription.dto';
import { GoogleCheckSubscriptionDto } from './dtos/google-check.subscribtion.dto';
import { AppleCheckSubscriptionDto } from './dtos/apple-check.subscribtion.dto';
import { Subscription } from './models/subscription.model';

@ProtectChild()
@ApiTags('Subscription')
@Controller('subscription')
export class SubscriptionController {
    constructor(private readonly subscriptionService: SubscriptionService) {}

    @Post('google-check')
    @ApiOkResponse()
    @HttpCode(HttpStatus.OK)
    checkGoogleUpdateDate(
        @Body() googleCheckSubscriptionDto: GoogleCheckSubscriptionDto,
        @HttpUser() user: User,
    ) {
        return this.subscriptionService.checkGoogleUpdateDate(
            googleCheckSubscriptionDto,
            user,
        );
    }

    @Post('apple-check')
    @ApiOkResponse()
    @HttpCode(HttpStatus.OK)
    checkAppleUpdateDate(
        @Body() appleCheckSubscriptionDto: AppleCheckSubscriptionDto,
        @HttpUser() user: User,
    ) {
        return this.subscriptionService.checkAppleUpdateDate(
            appleCheckSubscriptionDto,
            user,
        );
    }

    @Post()
    @ApiOkResponse({ type: Subscription })
    @HttpCode(HttpStatus.OK)
    async create(
        @Body() createSubscriptionDto: CreateSubscriptionDto,
        @HttpUser() user: User,
    ): Promise<Subscription> {
        return this.subscriptionService.create(createSubscriptionDto, user);
    }

    @Post(':id')
    @ApiOkResponse({ type: Subscription })
    @HttpCode(HttpStatus.OK)
    async update(
        @HttpUser() user: User,
        @Param('id', ParseIntPipe) id: number,
        @Body() updateSubscriptionDto: UpdateSubscriptionDto,
    ): Promise<Subscription> {
        return this.subscriptionService.update(id, updateSubscriptionDto, user);
    }

    @Delete(':id')
    @ApiOkResponse({ type: Subscription })
    @HttpCode(HttpStatus.OK)
    async delete(
        @HttpUser() user: User,
        @Param('id', ParseIntPipe) id: number,
    ): Promise<void> {
        return this.subscriptionService.delete(id, user);
    }
}
