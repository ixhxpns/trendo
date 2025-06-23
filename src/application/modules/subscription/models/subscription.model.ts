import { Entity, Column, OneToOne, JoinColumn } from 'typeorm';

import { AbstractEntity } from '@/common';

import { User } from '../../user/models/user.model';

@Entity('subscriptions')
export class Subscription extends AbstractEntity {
    @Column({ type: 'varchar', nullable: false })
    type: string;

    @Column({ type: 'timestamp', nullable: false })
    startDate: Date;

    @Column({ type: 'timestamp', nullable: false })
    endDate: Date;

    @Column({ type: 'text', nullable: true })
    description: string;

    @OneToOne(() => User, (user) => user.subscription, {
        onDelete: 'CASCADE',
    })
    @JoinColumn()
    user: User;
}
