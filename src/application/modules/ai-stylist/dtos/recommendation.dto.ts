/* eslint-disable @typescript-eslint/no-unsafe-argument */
import { IsOptional, IsString, IsNumber, IsArray } from 'class-validator';
import { Transform } from 'class-transformer';

export class RecommendationDto {
    @IsOptional()
    @IsString()
    temperature?: string;

    @IsOptional()
    @IsString()
    specificEvent?: string;

    @IsOptional()
    @IsString()
    dressCode?: string;

    @IsOptional()
    @IsString()
    duration?: string;

    @IsOptional()
    @IsNumber()
    @Transform(({ value }) => Number.parseFloat(value))
    durationHours?: number;

    @IsOptional()
    @IsString()
    anyConcerns?: string;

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
            return Object.values(value);
        }

        return [value];
    })
    activities?: string[];
}
