import { Type } from 'class-transformer';
import {
  IsBoolean,
  IsInt,
  IsNumber,
  IsOptional,
  IsUUID,
  Max,
  Min,
  ValidateIf,
} from 'class-validator';

export class CreateTripDto {
  @IsUUID()
  destinationId!: string;

  /** Marge de sécurité DSTF (minutes), entre 1 et 180. */
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(180)
  safetyMarginMinutes!: number;

  /**
   * Durée de trajet estimée (minutes). Si absent : défaut env / IA optionnelle.
   * @see TripsEtaService
   */
  @IsOptional()
  @Type(() => Number)
  @IsInt()
  @Min(1)
  @Max(24 * 60)
  estimatedTravelMinutes?: number;

  /**
   * Si `true`, tente `POST /v1/eta/refine` sur le microservice IA lorsque
   * `originLat` / `originLng` sont fournis et `AI_SERVICE_URL` est défini.
   */
  @IsOptional()
  @IsBoolean()
  useAiEtaRefinement?: boolean;

  @ValidateIf((o: CreateTripDto) => o.useAiEtaRefinement === true)
  @Type(() => Number)
  @IsNumber()
  @Min(-90)
  @Max(90)
  originLat?: number;

  @ValidateIf((o: CreateTripDto) => o.useAiEtaRefinement === true)
  @Type(() => Number)
  @IsNumber()
  @Min(-180)
  @Max(180)
  originLng?: number;
}
