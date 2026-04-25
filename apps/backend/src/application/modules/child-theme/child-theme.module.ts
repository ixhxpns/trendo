import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { ChildThemeController } from './child-theme.controller';
import { ChildThemeService } from './child-theme.service';
import { ChildTheme } from './models/child-theme.model';
import { ChildThemeRepository } from './repository/child-theme.repository';

@Module({
    imports: [TypeOrmModule.forFeature([ChildTheme])],
    controllers: [ChildThemeController],
    providers: [ChildThemeRepository, ChildThemeService],
})
export class ChildThemeModule {}
