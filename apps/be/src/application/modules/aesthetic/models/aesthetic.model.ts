import { Entity, Column, ManyToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';

@Entity('aesthetics')
export class Aesthetic extends AbstractEntity {
    @Column({
        type: 'varchar',
        nullable: false,
    })
    name: string;

    @Column({ type: 'varchar', nullable: false })
    imageUrl: string;

    @Column({ type: 'varchar', nullable: false })
    sex: string;

    @ManyToMany(() => User, (user) => user.aesthetics)
    users: User[];
}
