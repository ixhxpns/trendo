import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { ColorController } from './color.controller';
import { Color } from './models/color.model';
import { ColorRepository } from './repository/color.repository';
import { ColorService } from './color.service';

@Module({
    imports: [TypeOrmModule.forFeature([Color])],
    controllers: [ColorController],
    providers: [ColorRepository, ColorService],
})
export class ColorModule {}
