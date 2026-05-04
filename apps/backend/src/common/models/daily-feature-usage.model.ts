import { Column, Entity, ManyToOne, JoinColumn } from 'typeorm';

import { User } from '../../application/modules/user/models/user.model';

import { AbstractEntity } from './abstract.entity';

@Entity('daily_feature_usage')
export class DailyFeatureUsage extends AbstractEntity {
    @ManyToOne(() => User, {
        onDelete: 'CASCADE',
        nullable: false,
    })
    @JoinColumn({ name: 'user_id' })
    user: User;

    @Column({ type: 'varchar', nullable: false })
    resource: string;

    @Column({ type: 'date', nullable: false })
    usageDate: string;

    @Column({ type: 'int', default: 0 })
    usedCount: number;
}
