import { Inject, Injectable, InternalServerErrorException, Logger } from '@nestjs/common';
import type { SupabaseClient } from '@supabase/supabase-js';
import { SUPABASE_ADMIN_CLIENT } from '../supabase/supabase.constants';
import type { OutboundMessageKindValue } from './outbound-message-kind';

export type OutboundDeliveryStatus = 'queued' | 'sent' | 'delivered' | 'failed';

@Injectable()
export class OutboundMessagesRepository {
  private readonly log = new Logger(OutboundMessagesRepository.name);

  constructor(@Inject(SUPABASE_ADMIN_CLIENT) private readonly client: SupabaseClient) {}

  /**
   * Insère une ligne `queued`. Retourne `duplicate` si index unique (même trajet + destinataire + kind).
   */
  async tryInsertQueuedSms(params: {
    tripId: string;
    messageKind: OutboundMessageKindValue;
    recipientE164: string;
    body: string;
  }): Promise<{ id: string } | 'duplicate'> {
    const { data, error } = await this.client
      .from('outbound_messages')
      .insert({
        trip_id: params.tripId,
        channel: 'sms',
        body: params.body,
        status: 'queued',
        message_kind: params.messageKind,
        recipient_e164: params.recipientE164,
      })
      .select('id')
      .single();
    if (error) {
      if (error.code === '23505') {
        return 'duplicate';
      }
      throw new InternalServerErrorException(
        `outbound_messages insert: ${error.message} (${error.code})`,
      );
    }
    if (!data?.id) {
      throw new InternalServerErrorException('outbound_messages insert: aucune ligne');
    }
    return { id: data.id as string };
  }

  async updateAfterSend(
    id: string,
    status: Extract<OutboundDeliveryStatus, 'sent' | 'failed'>,
    providerMessageId?: string,
  ): Promise<void> {
    const patch: Record<string, unknown> = { status };
    if (providerMessageId) {
      patch.provider_message_id = providerMessageId;
    }
    const { error } = await this.client.from('outbound_messages').update(patch).eq('id', id);
    if (error) {
      this.log.warn(`outbound_messages updateAfterSend ${id}: ${error.message}`);
    }
  }

  /**
   * Webhook Twilio : met à jour par `MessageSid`.
   * @returns nombre de lignes mises à jour (0 si inconnu).
   */
  async updateStatusByProviderMessageId(
    providerMessageId: string,
    status: Extract<OutboundDeliveryStatus, 'delivered' | 'failed' | 'sent'>,
  ): Promise<number> {
    const { data, error } = await this.client
      .from('outbound_messages')
      .update({ status })
      .eq('provider_message_id', providerMessageId)
      .select('id');
    if (error) {
      this.log.warn(`outbound_messages webhook update: ${error.message}`);
      return 0;
    }
    return (data as { id: string }[] | null)?.length ?? 0;
  }
}
