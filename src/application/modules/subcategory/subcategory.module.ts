import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Subcategory } from './models/subcategory.model';
import { SubcategoryController } from './subcategory.controller';
import { SubcategoryService } from './subcategory.service';
import { SubcategoryRequests } from './rabbits/subcategory.requests';

@Module({
    imports: [TypeOrmModule.forFeature([Subcategory])],
    controllers: [SubcategoryController],
    providers: [SubcategoryService, SubcategoryRequests],
})
export class SubcategoryModule {}
