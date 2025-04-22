import { Entity, Column, ManyToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';
import { Item } from '../../item/models/item.model';

@Entity('colors')
export class Color extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    hex: string;

    @ManyToMany(() => User, (user) => user.colors)
    users: User[];

    @ManyToMany(() => Item, (item) => item.colors)
    items: Item[];
}
