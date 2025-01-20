import { Column, Entity, OneToMany } from 'typeorm';
import { Exclude } from 'class-transformer';

import { compare, hash } from '@/common';
import { AbstractEntity } from '@/common/abstract.entity';

import { Code } from '../../code/models';
import { SignupProviders } from '../enums/signup.providers.enum';

@Entity('users')
export class User extends AbstractEntity {
    @Column({ type: 'varchar', length: 255 })
    fullName: string;

    @Column('varchar', { length: 145, unique: true })
    email: string;

    @Exclude()
    @Column('varchar', { length: 120, nullable: true })
    password: string;

    @Column({ type: 'boolean', default: false })
    verified: boolean;

    @Column({
        type: 'varchar',
        default: SignupProviders.Local,
    })
    signupProvider: string;

    @Column({ type: 'boolean', default: false })
    efaEnabled: boolean;

    @OneToMany(() => Code, (code) => code.user)
    codes: Code[];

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
