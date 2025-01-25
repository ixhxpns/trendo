import { Column, Entity, ManyToOne } from 'typeorm';

import { alphanumericNanoid } from '@/common';
import { AbstractEntity } from '@/common/models/abstract.entity';

import { CodeType } from '../enums/code-type.enum';
import { User } from '../../user/models/user.model';

@Entity('codes')
export class Code extends AbstractEntity {
    @Column({ type: 'varchar', length: 255 })
    value: string;

    @Column({ type: 'enum', enum: CodeType })
    type: CodeType;

    @Column({ type: 'timestamp' })
    expiresAt: Date;

    @Column({ type: 'jsonb', nullable: true })
    metadata?: Record<string, unknown>;

    // Relations:
    @ManyToOne(() => User, (user) => user.codes, { eager: true })
    user: User;

    // Methods:
    generateCode(): void {
        this.value = alphanumericNanoid();
    }

    calculateExpiresAt(): void {
        if (this.expiresAt) {
            return undefined;
        }

        this.expiresAt = new Date();
        this.expiresAt.setMinutes(this.expiresAt.getMinutes() + 30);
    }

    isExpired(): boolean {
        return this.expiresAt < new Date();
    }
}
