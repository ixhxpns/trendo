import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { User } from '../user/models/user.model';

import { InspirationService } from './inspiration.service';
import { Inspiration } from './models/inspiration.model';
import { InspirationRepository } from './repository/inspiration.repository';
import { InspirationController } from './inspiration.controller';

@Module({
    imports: [TypeOrmModule.forFeature([Inspiration, User])],
    controllers: [InspirationController],
    providers: [InspirationRepository, InspirationService],
})
export class InspirationModule {}
