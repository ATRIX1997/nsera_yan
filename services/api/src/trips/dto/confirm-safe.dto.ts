import { IsOptional, IsString, MaxLength } from 'class-validator';

export class ConfirmSafeDto {
  @IsOptional()
  @IsString()
  @MaxLength(500)
  note?: string;
}
