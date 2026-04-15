import { TrustedContactChannel } from '../domain/trusted-contact-channel.enum';
import { mapTrustedContactRow, type TrustedContactRow } from './trusted-contact-row.mapper';

describe('mapTrustedContactRow', () => {
  it('mappe display_name / phone_e164 / preferred_channel vers le domaine API', () => {
    const row: TrustedContactRow = {
      id: 'a',
      user_id: 'u',
      display_name: 'Alice',
      phone_e164: '+33601020304',
      preferred_channel: TrustedContactChannel.SMS,
      created_at: '2026-01-01T00:00:00.000Z',
    };
    const out = mapTrustedContactRow(row);
    expect(out).toEqual({
      id: 'a',
      userId: 'u',
      name: 'Alice',
      phoneE164: '+33601020304',
      channel: TrustedContactChannel.SMS,
      createdAt: row.created_at,
      updatedAt: row.created_at,
    });
  });
});
