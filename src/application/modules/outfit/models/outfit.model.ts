import {
    Entity,
    Column,
    ManyToMany,
    JoinTable,
    ManyToOne,
    OneToMany,
    AfterLoad,
} from 'typeorm';
import { Exclude } from 'class-transformer';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';
import { Item } from '../../item/models/item.model';
import { Occasion } from '../../occasion/models/occasion.model';
import { OutfitWear } from '../../wear/models/outfit-wears.model';
import { Calendar } from '../../calendar/models/calendar.model';

@Entity('outfits')
export class Outfit extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    image?: string;

    @ManyToOne(() => User, (user) => user.outfits, {
        onDelete: 'CASCADE',
    })
    user: User;

    @ManyToOne(() => Occasion, (occasion) => occasion.outfits, {
        nullable: true,
        onDelete: 'SET NULL',
        eager: true,
    })
    occasion?: Occasion;

    @ManyToMany(() => Item)
    @JoinTable({
        name: 'outfits_items',
        joinColumn: { name: 'outfit_id', referencedColumnName: 'id' },
        inverseJoinColumn: { name: 'item_id', referencedColumnName: 'id' },
    })
    items: Item[];

    @OneToMany(() => Calendar, (calendars) => calendars.outfit)
    calendars: Calendar[];

    @Exclude()
    @OneToMany(() => OutfitWear, (wear) => wear.outfit, { eager: true })
    wearsHistory: OutfitWear[];

    wearsCount: number;

    @AfterLoad()
    calculateWearsCount() {
        this.wearsCount =
            this.wearsHistory?.filter((wear) => wear.wornAt < new Date())
                .length || 0;
    }
}
