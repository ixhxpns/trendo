import { Transform } from 'class-transformer';
import { IsEmail, IsNumber, IsOptional, MinLength } from 'class-validator';

import { Exists, Unique } from '@/common';

import { User } from '../models/user.model';

export class UpdateDto {
    @IsNumber()
    @Exists({ entity: User })
    id!: number;

    @IsOptional()
    @MinLength(4)
    @Unique({ entity: User })
    @Transform(({ value }) => value.toLowerCase())
    username?: string;

    @IsOptional()
    @IsEmail()
    @Unique({ entity: User })
    @Transform(({ value }) => value.toLowerCase())
    email?: string;

    @IsOptional()
    @MinLength(6)
    password?: string;
}
