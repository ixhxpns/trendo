import { Entity, Column, ManyToMany, JoinTable, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';
import { Item } from '../../item/models/item.model';
import { Occasion } from '../../occasion/models/occasion.model';

@Entity('outfits')
export class Outfit extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @ManyToOne(() => User, (user) => user.outfits, {
        onDelete: 'CASCADE',
    })
    user: User;

    @ManyToOne(() => Occasion, (occasion) => occasion.outfits, {
        nullable: true,
        onDelete: 'SET NULL',
    })
    occasion?: Occasion;

    @ManyToMany(() => Item)
    @JoinTable({
        name: 'outfits_items',
        joinColumn: { name: 'outfit_id', referencedColumnName: 'id' },
        inverseJoinColumn: { name: 'item_id', referencedColumnName: 'id' },
    })
    items: Item[];
}
