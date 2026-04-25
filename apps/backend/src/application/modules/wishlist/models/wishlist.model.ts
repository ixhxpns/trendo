import { Entity, Column, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';

@Entity('wishlists')
export class Wishlist extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    title: string;

    @Column({ type: 'varchar', nullable: true })
    photo?: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    brand?: string;

    @Column({ type: 'varchar', nullable: true })
    link?: string;

    @Column({ type: 'varchar', length: 50, nullable: true })
    price?: string;

    @Column({ type: 'varchar', length: 50, nullable: true })
    oldPrice?: string;

    @ManyToOne(() => User, (user) => user.wishlists, {
        onDelete: 'CASCADE',
    })
    user: User;
}
