import { Entity, Column, ManyToMany } from 'typeorm';

import { AbstractEntity } from '@/common/models/abstract.entity';

import { User } from '../../user/models/user.model';

@Entity('child_themes')
export class ChildTheme extends AbstractEntity {
    @Column({ type: 'varchar', length: 255, nullable: false })
    name: string;

    @Column({ type: 'varchar', nullable: false })
    imageUrl: string;

    @ManyToMany(() => User, (user) => user.childThemes)
    users: User[];
}
