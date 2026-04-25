import { IsEmail, IsNumber, IsOptional } from 'class-validator';

export class FindDto {
    @IsOptional()
    @IsNumber()
    public id?: number;

    @IsOptional()
    @IsEmail()
    public email?: string;
}
