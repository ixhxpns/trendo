import { Injectable } from '@nestjs/common';
import { InjectDataSource } from '@nestjs/typeorm';
import type { EntitySubscriberInterface, InsertEvent } from 'typeorm';
import { EventSubscriber } from 'typeorm';

import { Code } from '../models/code.model';

@Injectable()
@EventSubscriber()
export class CodeSubscriber implements EntitySubscriberInterface<Code> {
    constructor(@InjectDataSource() private readonly dataSource) {
        this.dataSource.subscribers.push(this);
    }

    listenTo() {
        return Code;
    }

    // generate code and expires_at
    beforeInsert(event: InsertEvent<Code>): void {
        event.entity.generateCode();
        event.entity.calculateExpiresAt();
    }
}
