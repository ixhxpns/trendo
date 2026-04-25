import { Entity, Column, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';
import { Occasion } from '../../occasion/models/occasion.model';

@Entity('outfit_checks')
export class OutfitCheck extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    image: string;

    @Column({ type: 'text' })
    generalFeedback?: string;

    @Column({ type: 'text' })
    style?: string;

    @Column({ type: 'text' })
    colorPattern?: string;

    @Column({ type: 'text' })
    clothesMatch?: string;

    @Column({ type: 'text' })
    tipsTricks?: string;

    @Column({ type: 'jsonb', nullable: true, name: 'ai_stilyst_check' })
    // eslint-disable-next-line @typescript-eslint/no-explicit-any
    aiStilystCheck?: Record<string, any>;

    @ManyToOne(() => User, (user) => user.outfitChecks, {
        onDelete: 'CASCADE',
    })
    user: User;

    @ManyToOne(() => Occasion, (occasion) => occasion.outfitChecks, {
        nullable: true,
        onDelete: 'SET NULL',
        eager: true,
    })
    occasion?: Occasion;
}
