import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { Pattern } from './models/pattern.model';
import { PatternController } from './pattern.controller';
import { PatternService } from './pattern.service';
import { PatternRepository } from './repository/pattern.repository';

@Module({
    imports: [TypeOrmModule.forFeature([Pattern])],
    controllers: [PatternController],
    providers: [PatternRepository, PatternService],
})
export class PatternModule {}
