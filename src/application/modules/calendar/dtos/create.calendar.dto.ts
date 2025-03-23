import { IsNotEmpty, IsNumber, IsPositive } from 'class-validator';
import { Transform, Type } from 'class-transformer';

export class CreateCalendarDto {
    @IsNumber()
    @IsPositive()
    @Transform(({ value }) => Number(value))
    outfitId?: number;

    @IsNotEmpty()
    @IsNumber()
    @IsPositive()
    @Transform(({ value }) => Number(value))
    occasionId: number;

    @IsNotEmpty()
    @Type(() => Date)
    @Transform(({ value }) => new Date(Number(value)))
    wearAt: Date;
}
