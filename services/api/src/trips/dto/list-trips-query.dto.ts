import { Transform } from 'class-transformer';
import { IsInt, IsOptional, Max, Min } from 'class-validator';

export class ListTripsQueryDto {
  @IsOptional()
  @Transform(({ value }) => {
    if (value === undefined || value === null || value === '') {
      return 20;
    }
    const n = Number(value);
    return Number.isFinite(n) ? n : 20;
  })
  @IsInt()
  @Min(1)
  @Max(100)
  limit!: number;

  @IsOptional()
  @Transform(({ value }) => {
    if (value === undefined || value === null || value === '') {
      return 0;
    }
    const n = Number(value);
    return Number.isFinite(n) ? n : 0;
  })
  @IsInt()
  @Min(0)
  offset!: number;
}
