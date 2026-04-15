import { Type } from 'class-transformer';
import { IsEnum, IsInt, IsOptional, Max, Min } from 'class-validator';

export enum AckArrivalOutcome {
  /** Poursuivre le trajet (sortie d’alerte). */
  CONTINUE = 'continue',
  /** Confirmer l’arrivée à destination (équivalent `POST …/complete`). */
  ARRIVED = 'arrived',
}

export class AckArrivalDto {
  @IsOptional()
  @IsEnum(AckArrivalOutcome)
  outcome?: AckArrivalOutcome;

  /**
   * Si trajet `active` en retard : décale `expected_arrival_at` de maintenant + N minutes (défaut 15).
   */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(180)
  extendEtaMinutes?: number;
}
