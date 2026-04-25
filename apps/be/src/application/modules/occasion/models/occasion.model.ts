import { Entity, Column, ManyToMany, OneToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';
import { Outfit } from '../../outfit/models/outfit.model';
import { Calendar } from '../../calendar/models/calendar.model';
import { OutfitCheck } from '../../ai-stylist/models/outfit-check.model';

@Entity('occasions')
export class Occasion extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    description: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    imageUrl: string;

    @ManyToMany(() => User, (user) => user.occasions)
    users: User[];

    @OneToMany(() => Outfit, (outfit) => outfit.occasion)
    outfits: Outfit[];

    @OneToMany(() => OutfitCheck, (outfitChecks) => outfitChecks.occasion)
    outfitChecks: OutfitCheck[];

    @OneToMany(() => Calendar, (calendars) => calendars.occasion)
    calendars: Calendar[];
}
