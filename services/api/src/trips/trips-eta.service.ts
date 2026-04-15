import { Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { randomUUID } from 'crypto';
import { AiClientService } from '../ai-client/ai-client.service';
import type { FavoriteDestination } from '../mvp/domain/favorite-destination.entity';
import { CreateTripDto } from './dto/create-trip.dto';

/**
 * Calcule `expected_arrival_at` au moment de la création du trajet.
 *
 * Ordre MVP :
 * 1. `estimatedTravelMinutes` dans le body si fourni.
 * 2. Sinon appel optionnel `AiClientService.refineEta` si `useAiEtaRefinement` + origine + `AI_SERVICE_URL`.
 * 3. Sinon défaut `NSERA_DEFAULT_TRAVEL_MINUTES` ou **45** minutes.
 */
@Injectable()
export class TripsEtaService {
  constructor(
    private readonly config: ConfigService,
    private readonly ai: AiClientService,
  ) {}

  async computeExpectedArrivalAtIso(params: {
    startedAt: Date;
    destination: FavoriteDestination;
    dto: CreateTripDto;
  }): Promise<string> {
    let travelMinutes = params.dto.estimatedTravelMinutes ?? this.defaultTravelMinutes();

    if (params.dto.useAiEtaRefinement) {
      const origin = this.originFromDto(params.dto);
      if (origin) {
        try {
          const res = await this.ai.refineEta({
            tripId: randomUUID(),
            origin,
            destination: { lat: params.destination.lat, lng: params.destination.lng },
            startedAt: params.startedAt.toISOString(),
          });
          if (Number.isFinite(res.etaMinutes) && res.etaMinutes > 0) {
            travelMinutes = Math.round(res.etaMinutes);
          }
        } catch {
          /* IA indisponible ou non configurée : garder travelMinutes courant */
        }
      }
    }

    const ms = params.startedAt.getTime() + travelMinutes * 60 * 1000;
    return new Date(ms).toISOString();
  }

  private defaultTravelMinutes(): number {
    const raw = this.config.get<string>('NSERA_DEFAULT_TRAVEL_MINUTES');
    const n = raw ? parseInt(raw, 10) : NaN;
    return Number.isFinite(n) && n > 0 ? n : 45;
  }

  private originFromDto(dto: CreateTripDto): { lat: number; lng: number } | null {
    if (
      dto.originLat !== undefined &&
      dto.originLng !== undefined &&
      Number.isFinite(dto.originLat) &&
      Number.isFinite(dto.originLng)
    ) {
      return { lat: dto.originLat, lng: dto.originLng };
    }
    return null;
  }
}
