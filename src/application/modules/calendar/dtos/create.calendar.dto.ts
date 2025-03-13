import { IsNotEmpty, IsNumber, IsPositive, IsOptional } from 'class-validator';
import { Transform, Type } from 'class-transformer';

export class CreateCalendarDto {
    @IsOptional()
    @IsNumber()
    @IsPositive()
    @Transform(({ value }) => Number(value))
    outfitId?: number;

    @IsOptional()
    @IsNumber()
    @IsPositive()
    @Transform(({ value }) => Number(value))
    occasionId?: number;

    @IsNotEmpty()
    @Type(() => Date)
    @Transform(({ value }) => new Date(Number(value)))
    wearAt: Date;
}
