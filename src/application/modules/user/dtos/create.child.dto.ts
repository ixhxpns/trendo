import {
    IsString,
    IsOptional,
    Length,
    IsEnum,
    IsInt,
    ValidateIf,
} from 'class-validator';

import {
    EyeColors,
    SkinColors,
    HairColors,
} from '../../color/enums/color-types.enum';
import { Gender } from '../enums/gender.enum';

export class CreateChildDto {
    @IsString()
    @Length(1, 255)
    firstName?: string;

    @IsEnum(Gender)
    gender?: Gender;

    @IsOptional()
    @IsString()
    height?: string;

    @ValidateIf((o) => o.eyeColor !== undefined)
    @IsEnum(EyeColors, { message: 'eyeColor must be a valid EyeColor' })
    eyeColor?: EyeColors;

    @ValidateIf((o) => o.skinColor !== undefined)
    @IsEnum(SkinColors, { message: 'skinColor must be a valid skinColor' })
    skinColor?: SkinColors;

    @ValidateIf((o) => o.hairColor !== undefined)
    @IsEnum(HairColors, { message: 'hairColor must be a valid hairColor' })
    hairColor?: HairColors;

    @IsInt()
    age: number;
}
