import {
    Entity,
    Column,
    ManyToOne,
    OneToMany,
    ManyToMany,
    JoinTable,
    AfterLoad,
} from 'typeorm';
import { Exclude } from 'class-transformer';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { Subcategory } from '../../subcategory/models/subcategory.model';
import { User } from '../../user/models/user.model';
import { ItemWear } from '../../wear/models/item-wears.model';
import { Color } from '../../color/models/color.model';

@Entity('items')
export class Item extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    pattern: string;

    @Column({ type: 'varchar', length: 255, nullable: false })
    brand?: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    image?: string;

    @Column({ type: 'varchar', length: 255, nullable: true })
    description?: string;

    // Relations:
    @ManyToOne(() => Subcategory, (subcategory) => subcategory.items, {
        eager: true,
        onDelete: 'CASCADE',
    })
    subcategory: Subcategory;

    @ManyToOne(() => User, (user) => user.items, {
        onDelete: 'CASCADE',
    })
    user: User;

    @Exclude()
    @OneToMany(() => ItemWear, (wear) => wear.item, { eager: true })
    wearsHistory: ItemWear[];

    @ManyToMany(() => Color, (color) => color.items, {
        cascade: true,
        eager: true,
    })
    @JoinTable({
        name: 'items_colors',
        joinColumn: {
            name: 'item_id',
            referencedColumnName: 'id',
        },
        inverseJoinColumn: {
            name: 'color_id',
            referencedColumnName: 'id',
        },
    })
    colors: Color[];

    wearsCount: number;

    @AfterLoad()
    calculateWearsCount() {
        this.wearsCount =
            this.wearsHistory?.filter((wear) => wear.wornAt < new Date())
                .length || 0;
    }
}
