import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Supercategory } from './models/supercategory.model';
import { SupercategoryService } from './supercategory.service';
import { SupercategoryController } from './supercategory.controller';

@Module({
    imports: [TypeOrmModule.forFeature([Supercategory])],
    controllers: [SupercategoryController],
    providers: [SupercategoryService],
})
export class SupercategoryModule {}
