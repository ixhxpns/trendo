import { Entity, Column, OneToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Brand } from './brand.model';

@Entity('brand_categories')
export class BrandCategory extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @OneToMany(() => Brand, (brand) => brand.category)
    brands: Brand[];
}
