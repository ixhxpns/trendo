import { Entity, Column, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Subcategory } from '../../subcategory/models/subcategory.model';

@Entity('default_items')
export class DefaultItem extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    color: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    pattern: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    brand: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    image?: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    description?: string;

    // Relations:
    @ManyToOne(() => Subcategory, (subcategory) => subcategory.defaultItems, {
        eager: true,
        onDelete: 'CASCADE',
    })
    subcategory: Subcategory;
}
