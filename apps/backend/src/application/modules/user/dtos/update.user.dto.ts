import {
    IsEmail,
    IsEnum,
    IsNumberString,
    IsOptional,
    IsString,
    Length,
    IsArray,
} from 'class-validator';
import { Transform } from 'class-transformer';

import { BodyShape } from '../enums/body.shape.enum';
import { StyleGoal } from '../enums/style-goal.enum';
import { Gender } from '../enums/gender.enum';
import {
    EyeColors,
    HairColors,
    SkinColors,
} from '../../color/enums/color-types.enum';

export class UpdateUserDto {
    @IsOptional()
    @IsEmail()
    email: string;

    @IsOptional()
    @IsString()
    @Length(1, 255)
    fullName?: string;

    @IsOptional()
    @IsString()
    username?: string;

    @IsOptional()
    @IsString()
    @Length(1, 20)
    phone?: string;

    @IsOptional()
    @IsString()
    @Length(1, 20)
    language?: string;

    @IsOptional()
    @IsString()
    @Length(1, 20)
    currency?: string;

    @IsOptional()
    @IsEnum(BodyShape)
    bodyShape?: BodyShape;

    @IsOptional()
    @IsEnum(Gender)
    gender?: Gender;

    @IsOptional()
    @IsString()
    height?: string;

    @IsOptional()
    @IsArray()
    @IsString({ each: true })
    @Transform(({ value }) => {
        if (!value) {
            return [];
        }

        if (Array.isArray(value)) {
            return value;
        }

        if (typeof value === 'object') {
            // eslint-disable-next-line @typescript-eslint/no-unsafe-argument
            return Object.values(value);
        }

        return [value];
    })
    lifestyle?: string[];

    @IsOptional()
    @IsString()
    cultural?: string;

    @IsOptional()
    @IsEnum(EyeColors)
    eyeColor?: EyeColors;

    @IsOptional()
    @IsEnum(SkinColors)
    skinColor?: SkinColors;

    @IsOptional()
    @IsEnum(HairColors)
    hairColor?: HairColors;

    @IsOptional()
    @IsEnum(StyleGoal)
    styleGoal?: StyleGoal;

    @IsOptional()
    @IsNumberString()
    birthDate?: number;

    @IsOptional()
    @IsString()
    profileImage?: string;

    @IsOptional()
    @IsString()
    fullHeightPhoto?: string;
}
