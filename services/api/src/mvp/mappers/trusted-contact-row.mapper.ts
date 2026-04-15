import { TrustedContactChannel } from '../domain/trusted-contact-channel.enum';
import { TrustedContact } from '../domain/trusted-contact.entity';

export type TrustedContactRow = {
  id: string;
  user_id: string;
  display_name: string;
  phone_e164: string;
  preferred_channel: TrustedContactChannel;
  created_at: string;
};

export function mapTrustedContactRow(r: TrustedContactRow): TrustedContact {
  const createdAt = r.created_at;
  return {
    id: r.id,
    userId: r.user_id,
    name: r.display_name,
    phoneE164: r.phone_e164,
    channel: r.preferred_channel,
    createdAt,
    updatedAt: createdAt,
  };
}
