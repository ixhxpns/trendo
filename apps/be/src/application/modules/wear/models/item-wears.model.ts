import { Entity, Column, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Item } from '../../item/models/item.model';
import { User } from '../../user/models/user.model';

@Entity('item_wears')
export class ItemWear extends AbstractEntity {
    @ManyToOne(() => Item, (item) => item.wearsHistory, {
        onDelete: 'CASCADE',
    })
    item: Item;

    @ManyToOne(() => User, (user) => user.itemWears, {
        onDelete: 'CASCADE',
    })
    user: User;

    @Column({ nullable: true })
    calendarId?: number;

    @Column({ type: 'timestamp', nullable: false })
    wornAt: Date;
}
