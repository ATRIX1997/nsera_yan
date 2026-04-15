import { TripStatus } from '../domain/trip-status.enum';
import { mapTripRow, type TripRow } from './trip-row.mapper';

describe('mapTripRow', () => {
  it('mappe safety_margin_minutes et timestamps optionnels', () => {
    const row: TripRow = {
      id: 't1',
      user_id: 'u1',
      destination_id: 'd1',
      safety_margin_minutes: 12,
      status: TripStatus.ACTIVE,
      started_at: '2026-04-05T10:00:00.000Z',
      expected_arrival_at: null,
      closed_at: null,
      metadata: { k: 1 },
    };
    const out = mapTripRow(row);
    expect(out.safetyMarginMinutes).toBe(12);
    expect(out.startedAt).toBe(row.started_at);
    expect(out.expectedArrivalAt).toBeUndefined();
    expect(out.closedAt).toBeUndefined();
    expect(out.metadata).toEqual({ k: 1 });
  });
});
