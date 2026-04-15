export interface TripEventsRepository {
  append(tripId: string, eventType: string, payload: Record<string, unknown>): Promise<void>;
}
