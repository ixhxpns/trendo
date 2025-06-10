import { Entity, Column, ManyToOne } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';

@Entity('inspirations')
export class Inspiration extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    image: string;

    @ManyToOne(() => User, (user) => user.outfits, {
        onDelete: 'CASCADE',
    })
    user: User;
}
