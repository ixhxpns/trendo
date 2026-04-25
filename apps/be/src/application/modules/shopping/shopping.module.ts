import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { HttpModule } from '@nestjs/axios';

import { Subscription } from '../subscription/models/subscription.model';

import { ShoppingService } from './shopping.service';
import { ShoppingController } from './shopping.controller';

@Module({
    imports: [HttpModule, TypeOrmModule.forFeature([Subscription])],
    providers: [ShoppingService],
    controllers: [ShoppingController],
    exports: [ShoppingService],
})
export class ShoppingModule {}
