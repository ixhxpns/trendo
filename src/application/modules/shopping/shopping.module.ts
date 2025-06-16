import { Module } from '@nestjs/common';
import { HttpModule } from '@nestjs/axios';

import { ShoppingService } from './shopping.service';
import { ShoppingController } from './shopping.controller';

@Module({
    imports: [HttpModule],
    providers: [ShoppingService],
    controllers: [ShoppingController],
    exports: [ShoppingService],
})
export class ShoppingModule {}
