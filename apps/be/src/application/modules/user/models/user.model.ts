import {
    Column,
    Entity,
    JoinTable,
    ManyToMany,
    ManyToOne,
    OneToMany,
    OneToOne,
} from 'typeorm';
import { Exclude } from 'class-transformer';

import { compare, hash } from '@/common';
import { AbstractEntity } from '@/common/models/abstract.entity';

import { Code } from '../../code/models';
import { SignupProviders } from '../enums/signup.providers.enum';
import { BodyMeasurement } from '../../body-measurements/models/body-measurement.model';
import { Style } from '../../style/models/style.model';
import { Occasion } from '../../occasion/models/occasion.model';
import { Color } from '../../color/models/color.model';
import { Pattern } from '../../patterns/models/pattern.model';
import { Expectation } from '../../expectation/models/expectation.model';
import { BodyShape } from '../enums/body.shape.enum';
import { Item } from '../../item/models/item.model';
import { Outfit } from '../../outfit/models/outfit.model';
import { ItemWear } from '../../wear/models/item-wears.model';
import { OutfitWear } from '../../wear/models/outfit-wears.model';
import { Calendar } from '../../calendar/models/calendar.model';
import { Wishlist } from '../../wishlist/models/wishlist.model';
import { Subscription } from '../../subscription/models/subscription.model';
import {
    EyeColors,
    SkinColors,
    HairColors,
} from '../../color/enums/color-types.enum';
import { Aesthetic } from '../../aesthetic/models/aesthetic.model';
import { Brand } from '../../brand/models/brand.model';
import { ChildTheme } from '../../child-theme/models/child-theme.model';
import { OutfitCheck } from '../../ai-stylist/models/outfit-check.model';

@Entity('users')
export class User extends AbstractEntity {
    @Column({ type: 'varchar' })
    firstName: string;

    @Column({ type: 'varchar' })
    lastName: string;

    @Column('varchar', { nullable: true })
    username: string;

    @Column('varchar', { unique: true })
    email: string;

    @Exclude()
    @Column('varchar', { length: 120, nullable: true })
    password: string;

    @Column('varchar', { length: 20, unique: true, nullable: true })
    phone: string;

    @Column('varchar', { length: 20, nullable: true })
    language: string;

    @Column('varchar', { length: 20, nullable: true })
    currency: string;

    @Column({ type: 'boolean', default: false })
    verified: boolean;

    @Column({
        type: 'varchar',
        default: SignupProviders.Local,
    })
    signupProvider: string;

    @Column({ type: 'boolean', default: false })
    efaEnabled: boolean;

    @Column({
        type: 'varchar',
        default: BodyShape.Rectangle,
    })
    bodyShape: string;

    @Column({
        type: 'varchar',
        default: EyeColors.Brown,
    })
    eyeColor: string;

    @Column({
        type: 'varchar',
        default: SkinColors.Brown,
    })
    skinColor: string;

    @Column({
        type: 'varchar',
        default: HairColors.Brown,
    })
    hairColor: string;

    @Column('varchar', { nullable: true })
    gender: string;

    @Column('varchar', { nullable: true })
    height: string;

    @Column('varchar', { nullable: true })
    lifestyle: string;

    @Column('varchar', { nullable: true })
    cultural: string;

    @Column('varchar', { nullable: true })
    styleGoal: string;

    @Column({ type: 'timestamp', nullable: true })
    birthDate: Date;

    @Column({ type: 'varchar', nullable: true })
    profileImage?: string;

    @Column({ type: 'varchar', nullable: true })
    fullHeightPhoto?: string;

    @Column({ type: 'boolean', default: false })
    isChild: boolean;

    // Relations:
    @ManyToOne(() => User, (user) => user.children)
    parent: User;

    @OneToMany(() => User, (user) => user.parent)
    children: User[];

    @OneToMany(() => Code, (code) => code.user)
    codes: Code[];

    @OneToMany(() => Item, (item) => item.user)
    items: Item[];

    @OneToMany(() => Wishlist, (wishlist) => wishlist.user)
    wishlists: Wishlist[];

    @OneToMany(() => Outfit, (outfit) => outfit.user)
    outfits: Outfit[];

    @OneToMany(() => OutfitCheck, (outfitChecks) => outfitChecks.user)
    outfitChecks: OutfitCheck[];

    @OneToOne(
        () => BodyMeasurement,
        (bodyMeasurement) => bodyMeasurement.user,
        { eager: true },
    )
    bodyMeasurement: BodyMeasurement;

    @OneToOne(() => Subscription, (subscription) => subscription.user, {
        eager: true,
    })
    subscription: Subscription;

    @ManyToMany(() => ChildTheme, (childTheme) => childTheme.users, {
        cascade: true,
        eager: true,
    })
    @JoinTable({
        name: 'child_themes_users',
        joinColumn: {
            name: 'user_id',
            referencedColumnName: 'id',
        },
        inverseJoinColumn: {
            name: 'child_theme_id',
            referencedColumnName: 'id',
        },
    })
    childThemes: ChildTheme[];

    @ManyToMany(() => Style, (style) => style.users, {
        cascade: true,
        eager: true,
    })
    @JoinTable({
        name: 'styles_users',
        joinColumn: {
            name: 'user_id',
            referencedColumnName: 'id',
        },
        inverseJoinColumn: {
            name: 'style_id',
            referencedColumnName: 'id',
        },
    })
    styles: Style[];

    @ManyToMany(() => Aesthetic, (aesthetic) => aesthetic.users, {
        cascade: true,
        eager: true,
    })
    @JoinTable({
        name: 'aesthetics_users',
        joinColumn: {
            name: 'user_id',
            referencedColumnName: 'id',
        },
        inverseJoinColumn: {
            name: 'aesthetic_id',
            referencedColumnName: 'id',
        },
    })
    aesthetics: Aesthetic[];

    @ManyToMany(() => Brand, (brand) => brand.users, {
        eager: true,
    })
    @JoinTable({
        name: 'brands_users',
        joinColumn: { name: 'user_id', referencedColumnName: 'id' },
        inverseJoinColumn: { name: 'brand_id', referencedColumnName: 'id' },
    })
    brands: Brand[];

    @ManyToMany(() => Color, (color) => color.users, {
        cascade: true,
        eager: true,
    })
    @JoinTable({
        name: 'colors_users',
        joinColumn: {
            name: 'user_id',
            referencedColumnName: 'id',
        },
        inverseJoinColumn: {
            name: 'color_id',
            referencedColumnName: 'id',
        },
    })
    colors: Color[];

    @ManyToMany(() => Expectation, (expectation) => expectation.users, {
        cascade: true,
        eager: true,
    })
    @JoinTable({
        name: 'expectations_users',
        joinColumn: {
            name: 'user_id',
            referencedColumnName: 'id',
        },
        inverseJoinColumn: {
            name: 'expectation_id',
            referencedColumnName: 'id',
        },
    })
    expectations: Expectation[];

    @ManyToMany(() => Pattern, (pattern) => pattern.users, {
        cascade: true,
        eager: true,
    })
    @JoinTable({
        name: 'patterns_users',
        joinColumn: {
            name: 'user_id',
            referencedColumnName: 'id',
        },
        inverseJoinColumn: {
            name: 'pattern_id',
            referencedColumnName: 'id',
        },
    })
    patterns: Pattern[];

    @ManyToMany(() => Occasion, (occasion) => occasion.users, {
        cascade: true,
        eager: true,
    })
    @JoinTable({
        name: 'occasions_users',
        joinColumn: {
            name: 'user_id',
            referencedColumnName: 'id',
        },
        inverseJoinColumn: {
            name: 'occasion_id',
            referencedColumnName: 'id',
        },
    })
    occasions: Occasion[];

    @OneToMany(() => Calendar, (calendars) => calendars.user)
    calendars: Calendar[];

    @OneToMany(() => ItemWear, (itemWear) => itemWear.user)
    itemWears: ItemWear[];

    @OneToMany(() => OutfitWear, (outfitWear) => outfitWear.user)
    outfitWears: OutfitWear[];

    // Methods:
    comparePassword(password: string): boolean {
        return compare(password, this.password);
    }

    hashPassword(password: string): void {
        this.password = hash(password);
    }

    /**
     * Temps:
     */
    @Exclude()
    tempPassword: string;
}
