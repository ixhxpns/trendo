import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { ItemController } from './item.controller';
import { ItemService } from './item.service';
import { Item } from './models/item.model';
import { ItemRepository } from './repository/item.repository';

@Module({
    imports: [TypeOrmModule.forFeature([Item])],
    controllers: [ItemController],
    providers: [ItemRepository, ItemService],
})
export class ItemModule {}
