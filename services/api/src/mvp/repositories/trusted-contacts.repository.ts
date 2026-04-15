import { TrustedContactChannel } from '../domain/trusted-contact-channel.enum';
import { TrustedContact } from '../domain/trusted-contact.entity';

export interface CreateTrustedContactInput {
  name: string;
  phoneE164: string;
  channel: TrustedContactChannel;
}

export interface UpdateTrustedContactInput {
  name?: string;
  phoneE164?: string;
  channel?: TrustedContactChannel;
}

export interface TrustedContactsRepository {
  create(userId: string, input: CreateTrustedContactInput): Promise<TrustedContact>;
  findAllByUser(userId: string): Promise<TrustedContact[]>;
  findById(userId: string, id: string): Promise<TrustedContact | null>;
  update(
    userId: string,
    id: string,
    input: UpdateTrustedContactInput,
  ): Promise<TrustedContact | null>;
  delete(userId: string, id: string): Promise<boolean>;
}
