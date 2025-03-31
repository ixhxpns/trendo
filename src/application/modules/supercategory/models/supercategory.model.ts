import { Entity, Column, OneToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Category } from '../../category/models/category.model';

@Entity('supercategories')
export class Supercategory extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @OneToMany(() => Category, (categories) => categories.supercategory)
    categories: Category[];
}
