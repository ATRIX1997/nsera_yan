/** Point de trace simplifié pour évaluation d’anomalies (MVP). */
export interface TracePointDto {
  /** ISO 8601 */
  at: string;
  lat: number;
  lng: number;
  accuracyM?: number;
}

export interface AnomalyEvaluateRequestDto {
  tripId?: string;
  points: TracePointDto[];
}

export interface AnomalyEvaluateResponseDto {
  score: number;
  reasons: string[];
}
