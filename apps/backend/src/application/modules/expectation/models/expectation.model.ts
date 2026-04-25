import { Entity, Column, ManyToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';

@Entity('expectations')
export class Expectation extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @ManyToMany(() => User, (user) => user.expectations)
    users: User[];
}
