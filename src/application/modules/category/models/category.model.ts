import { Entity, Column, OneToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Subcategory } from '../../subcategory/models/subcategory.model';

@Entity('categories')
export class Category extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    // Relations:
    @OneToMany(() => Subcategory, (subcategories) => subcategories.category)
    subcategories: Subcategory[];
}
