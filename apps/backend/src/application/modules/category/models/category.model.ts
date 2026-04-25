import { Entity, Column, OneToMany, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Subcategory } from '../../subcategory/models/subcategory.model';
import { Supercategory } from '../../supercategory/models/supercategory.model';

@Entity('categories')
export class Category extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    // Relations:
    @OneToMany(() => Subcategory, (subcategories) => subcategories.category)
    subcategories: Subcategory[];

    @ManyToOne(
        () => Supercategory,
        (supercategory) => supercategory.categories,
        {
            eager: true,
        },
    )
    supercategory: Supercategory;
}
