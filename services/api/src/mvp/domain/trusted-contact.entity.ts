import { TrustedContactChannel } from './trusted-contact-channel.enum';

export interface TrustedContact {
  id: string;
  userId: string;
  /** Exposé API (`name`) ; colonne SQL `display_name`. */
  name: string;
  phoneE164: string;
  channel: TrustedContactChannel;
  createdAt: string;
  updatedAt: string;
}
