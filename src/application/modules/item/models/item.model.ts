import { Entity, Column, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Subcategory } from '../../subcategory/models/subcategory.model';
import { User } from '../../user/models/user.model';

@Entity('items')
export class Item extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    color: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    pattern: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    brand?: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    image?: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    description?: string;

    @Column({ type: 'int', default: 0 })
    wears: number;

    // Relations:
    @ManyToOne(() => Subcategory, (subcategory) => subcategory.items, {
        eager: true,
        onDelete: 'CASCADE',
    })
    subcategory: Subcategory;

    @ManyToOne(() => User, (user) => user.items, {
        onDelete: 'CASCADE',
    })
    user: User;
}
