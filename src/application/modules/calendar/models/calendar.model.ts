import { Entity, Column, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';
import { User } from '@/application/modules/user/models/user.model';

import { Occasion } from '../../occasion/models/occasion.model';
import { Outfit } from '../../outfit/models/outfit.model';

@Entity('calendar')
export class Calendar extends AbstractEntity {
    @ManyToOne(() => Outfit, (outfit) => outfit.calendars, {
        nullable: true,
        onDelete: 'SET NULL',
    })
    outfit?: Outfit;

    @ManyToOne(() => Occasion, (occasion) => occasion.calendars, {
        nullable: false,
        onDelete: 'CASCADE',
    })
    occasion: Occasion;

    @Column({ type: 'timestamp', nullable: false })
    wearAt: Date;

    @ManyToOne(() => User, (user) => user.calendars, {
        onDelete: 'CASCADE',
    })
    user: User;
}
