import type { GeoPointDto } from './geo-point.dto';

export interface EtaRefineRequestDto {
  tripId: string;
  origin: GeoPointDto;
  destination: GeoPointDto;
  /** ISO 8601 */
  startedAt: string;
}

export interface EtaRefineResponseDto {
  etaMinutes: number;
  confidence: number;
}
