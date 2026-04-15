import { Type } from 'class-transformer';
import { IsNumber, IsOptional } from 'class-validator';

export class TripHeartbeatDto {
  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  lat?: number;

  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  lng?: number;

  /** Optionnel : le client peut renvoyer une ETA révisée en minutes (non persistée seule, le timer utilise `expected_arrival_at` DB). */
  @IsOptional()
  @Type(() => Number)
  @IsNumber()
  estimatedTravelMinutes?: number;
}
