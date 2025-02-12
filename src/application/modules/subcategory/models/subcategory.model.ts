import { Entity, Column, ManyToOne, OneToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Category } from '../../category/models/category.model';
import { Item } from '../../item/models/item.model';
import { DefaultItem } from '../../item/models/default.item.model';

@Entity('subcategories')
export class Subcategory extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    // Relations:
    @ManyToOne(() => Category, (category) => category.subcategories, {
        eager: true,
    })
    category: Category;

    @OneToMany(() => Item, (items) => items.subcategory)
    items: Item[];

    @OneToMany(() => DefaultItem, (items) => items.subcategory)
    defaultItems: DefaultItem[];
}
