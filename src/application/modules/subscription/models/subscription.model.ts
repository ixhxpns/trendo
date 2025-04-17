import { Entity, Column, Index } from 'typeorm';

import { AbstractEntity } from '@/common';

@Entity('subscriptions')
export class Subscription extends AbstractEntity {
    @Column()
    @Index('idx_subscriptions_name')
    name: string;

    @Column()
    @Index('idx_subscriptions_platform')
    platform: string;

    @Column()
    @Index('idx_subscriptions_sku')
    sku: string;

    @Column({ type: 'numeric', nullable: true })
    price: number;

    @Column({ type: 'text', nullable: true })
    description: string;
}
