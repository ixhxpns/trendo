import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Brand } from './models/brand.model';
import { BrandRepository } from './repository/brand.repository';
import { BrandService } from './brand.service';
import { BrandController } from './brand.controller';
import { BrandCategory } from './models/brand.category.model';

@Module({
    imports: [TypeOrmModule.forFeature([Brand, BrandCategory])],
    controllers: [BrandController],
    providers: [BrandRepository, BrandService],
})
export class BrandModule {}
