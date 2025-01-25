import { Entity, Column, OneToOne, JoinColumn } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';

@Entity('body_measurements')
export class BodyMeasurement extends AbstractEntity {
    @Column({ type: 'numeric', precision: 5, scale: 2 })
    height: number;

    @Column({ type: 'numeric', precision: 5, scale: 2, nullable: true })
    weight: number;

    @Column({ type: 'numeric', precision: 5, scale: 2, nullable: true })
    chest: number;

    @Column({ type: 'numeric', precision: 5, scale: 2, nullable: true })
    waist: number;

    @Column({ type: 'numeric', precision: 5, scale: 2, nullable: true })
    hips: number;

    @Column({ type: 'numeric', precision: 4, scale: 1, nullable: true })
    shoeSize: number;

    @Column({ type: 'int', precision: 4, scale: 1 })
    clothingSize: number;

    @OneToOne(() => User, (user) => user.bodyMeasurement, {
        onDelete: 'CASCADE',
    })
    @JoinColumn()
    user: User;
}
