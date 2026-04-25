import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { StyleRepository } from './repository/style.repository';
import { StyleController } from './style.controller';
import { StyleService } from './style.service';
import { Style } from './models/style.model';

@Module({
    imports: [TypeOrmModule.forFeature([Style])],
    controllers: [StyleController],
    providers: [StyleRepository, StyleService],
})
export class StyleModule {}
