import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';

import { JwtService } from '@/common/services/jwt.service';

import { User } from '../models/user.model';
import type { CreateChildDto } from '../dtos/create.child.dto';
import { BodyShape } from '../enums/body.shape.enum';
import { SignupProviders } from '../enums/signup.providers.enum';
import type { UpdateChildDto } from '../dtos/update.child.dto';
import type { IJwtPayload } from '../../auth/interfaces';

@Injectable()
export class ChildService {
    constructor(
        private readonly jwt: JwtService,

        @InjectRepository(User)
        public readonly repository: Repository<User>,
    ) {}

    async loginASChild(id: number, user: User) {
        const child = await this.getChild(id, user);

        const payload: IJwtPayload = {
            sub: child.id,
            efa: child.efaEnabled,
            email: child.email,
        };

        const accessToken = this.jwt.accessToken(payload);
        const refreshToken = this.jwt.refreshToken(payload);

        return {
            accessToken,
            refreshToken,
        };
    }

    async getChild(id: number, user: User): Promise<User> {
        const child = await this.repository.findOne({
            where: { id, parent: { id: user.id } },
        });

        if (!child) {
            throw new Error(`Child with id ${id} not found`);
        }

        return child;
    }

    async getChilds(user: User): Promise<User[]> {
        return this.repository.find({
            where: { parent: { id: user.id } },
        });
    }

    //TODO: check if user has subscription
    async createChild(createChildDto: CreateChildDto, user: User) {
        const {
            firstName,
            gender,
            height,
            eyeColor,
            hairColor,
            skinColor,
            age,
        } = createChildDto;
        const child = this.repository.create({
            firstName,
            gender,
            height,
            birthDate: this.getDateYearsAgo(age),
            eyeColor: eyeColor || user.eyeColor,
            hairColor: hairColor || user.hairColor,
            skinColor: skinColor || user.skinColor,
            parent: user,
            email: `${Date.now()}_${firstName}_${user.email}`,
            isChild: true,
            verified: true,
            efaEnabled: false,
            bodyShape: BodyShape.Rectangle,
            signupProvider: SignupProviders.Local,
        });
        const res = await this.repository.save(child);

        return res;
    }

    async updateChild(
        id: number,
        user: User,
        updateChildDto: UpdateChildDto,
    ): Promise<User> {
        const child = await this.getChild(id, user);

        Object.assign(child, updateChildDto);

        if (updateChildDto.age) {
            child.birthDate = this.getDateYearsAgo(updateChildDto.age);
        }

        return this.repository.save(child);
    }

    async deleteChild(id: number, user: User): Promise<User> {
        const child = await this.getChild(id, user);

        return this.repository.remove(child);
    }

    private getDateYearsAgo(years: number): Date {
        const date = new Date();
        date.setFullYear(date.getFullYear() - years);

        return date;
    }
}
