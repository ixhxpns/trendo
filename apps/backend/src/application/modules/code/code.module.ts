import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';

import { CodeRepository } from './repository';
import { Code } from './models';
import { CodeController } from './code.controller';
import { CodeService } from './code.service';
import { CodeEvents } from './rabbits';
import { CodeRequest } from './rabbits/code.request';
import { CodeSubscriber } from './subscribers';

@Module({
    imports: [TypeOrmModule.forFeature([Code])],
    controllers: [CodeController],
    providers: [
        CodeRepository,
        CodeService,
        CodeEvents,
        CodeRequest,
        CodeSubscriber,
    ],
})
export class CodeModule {}
