import { Entity, Column, ManyToOne, ManyToMany, JoinColumn } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';

import { BrandCategory } from './brand.category.model';

@Entity('brands')
export class Brand extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    imageUrl: string;

    @ManyToOne(() => BrandCategory, (category) => category.brands, {
        onDelete: 'CASCADE',
        eager: true,
    })
    @JoinColumn({ name: 'brand_category_id' })
    category: BrandCategory;

    @ManyToMany(() => User, (user) => user.brands)
    users: User[];
}
