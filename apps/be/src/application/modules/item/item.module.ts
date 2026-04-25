import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Color } from '../color/models/color.model';

import { ItemController } from './item.controller';
import { ItemService } from './services/item.service';
import { Item } from './models/item.model';
import { ItemRepository } from './repositories/item.repository';
import { DefaultItem } from './models/default.item.model';
import { DefaultItemService } from './services/default.item.service';
import { DefaultItemRepository } from './repositories/default.item.repository';
import { ItemRequests } from './rabbits/item.requests';

@Module({
    imports: [TypeOrmModule.forFeature([Item, DefaultItem, Color])],
    controllers: [ItemController],
    providers: [
        ItemRepository,
        ItemService,
        DefaultItemRepository,
        DefaultItemService,
        ItemRequests,
    ],
})
export class ItemModule {}
