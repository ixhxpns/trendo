import { ApiProperty } from '@nestjs/swagger';
import { BaseEntity, Column, PrimaryGeneratedColumn } from 'typeorm';

export class AbstractEntity extends BaseEntity {
    @ApiProperty()
    @PrimaryGeneratedColumn()
    id: number;

    @ApiProperty()
    @Column({ type: 'timestamp', default: 'CURRENT_TIMESTAMP' })
    createdAt: Date;

    @ApiProperty()
    @Column({
        type: 'timestamp',
        default: 'CURRENT_TIMESTAMP',
        onUpdate: 'CURRENT_TIMESTAMP',
    })
    updatedAt: Date;
}
