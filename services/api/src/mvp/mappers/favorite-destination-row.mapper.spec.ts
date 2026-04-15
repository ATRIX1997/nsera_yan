import { mapFavoriteDestinationViewRow, type DestinationViewRow } from './favorite-destination-row.mapper';

describe('mapFavoriteDestinationViewRow', () => {
  it('expose addressText et duplique createdAt en updatedAt', () => {
    const row: DestinationViewRow = {
      id: 'd1',
      user_id: 'u1',
      name: 'Domicile',
      address_text: '1 rue de Paris',
      lng: 2.3,
      lat: 48.8,
      created_at: '2026-04-05T12:00:00.000Z',
    };
    const out = mapFavoriteDestinationViewRow(row);
    expect(out.addressText).toBe('1 rue de Paris');
    expect(out.updatedAt).toBe(out.createdAt);
    expect(out.lng).toBe(2.3);
    expect(out.lat).toBe(48.8);
  });

  it('normalise address_text null en undefined', () => {
    const row: DestinationViewRow = {
      id: 'd1',
      user_id: 'u1',
      name: 'X',
      address_text: null,
      lng: 0,
      lat: 0,
      created_at: '2026-04-05T12:00:00.000Z',
    };
    expect(mapFavoriteDestinationViewRow(row).addressText).toBeUndefined();
  });
});
