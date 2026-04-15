import { TripStatus } from '../mvp/domain/trip-status.enum';
import { describeLastKnownPositionForSms } from './trip-metadata-position';

describe('describeLastKnownPositionForSms', () => {
  const base = {
    id: 't',
    userId: 'u',
    destinationId: 'd',
    safetyMarginMinutes: 1,
    status: TripStatus.ACTIVE,
    startedAt: '',
    metadata: {},
  };

  it('retourne une chaîne vide sans position', () => {
    expect(describeLastKnownPositionForSms(base as never)).toBe('');
  });

  it('formate lat/lng arrondis', () => {
    const trip = {
      ...base,
      metadata: { lastKnownPosition: { lat: 48.85661, lng: 2.35222 } },
    };
    expect(describeLastKnownPositionForSms(trip as never)).toContain('48.8566');
    expect(describeLastKnownPositionForSms(trip as never)).toContain('2.3522');
  });
});
