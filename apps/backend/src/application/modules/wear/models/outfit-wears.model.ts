import { Entity, Column, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Outfit } from '../../outfit/models/outfit.model';
import { User } from '../../user/models/user.model';

@Entity('outfit_wears')
export class OutfitWear extends AbstractEntity {
    @ManyToOne(() => Outfit, (outfit) => outfit.wearsHistory, {
        onDelete: 'CASCADE',
    })
    outfit: Outfit;

    @ManyToOne(() => User, (user) => user.outfitWears, {
        onDelete: 'CASCADE',
    })
    user: User;

    @Column({ nullable: true })
    calendarId?: number;

    @Column({ type: 'timestamp', nullable: false })
    wornAt: Date;
}
