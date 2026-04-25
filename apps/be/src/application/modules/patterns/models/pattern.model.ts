import { Entity, Column, ManyToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';

@Entity('patterns')
export class Pattern extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', nullable: false })
    imageUrl: string;

    @ManyToMany(() => User, (user) => user.patterns)
    users: User[];
}
