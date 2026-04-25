import { IsNotEmpty, IsNumber, IsPositive } from 'class-validator';
import { Transform } from 'class-transformer';

export class MarkWearDto {
    @IsNotEmpty()
    @IsNumber()
    @IsPositive()
    @Transform(({ value }) => Number(value))
    date: number;
}
