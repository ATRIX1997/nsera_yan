import {
  BadRequestException,
  Controller,
  ForbiddenException,
  HttpCode,
  Post,
  Req,
  Body,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Request } from 'express';
import { OutboundMessagesRepository } from './outbound-messages.repository';
import { validateTwilioWebhookRequest } from './twilio-signature';

/**
 * Webhooks Twilio (sans JWT). La sécurité repose sur `X-Twilio-Signature` + `TWILIO_AUTH_TOKEN`.
 */
@Controller('webhooks/twilio')
export class TwilioWebhooksController {
  constructor(
    private readonly config: ConfigService,
    private readonly outbound: OutboundMessagesRepository,
  ) {}

  /**
   * Statut de livraison SMS (`StatusCallback`).
   * Corps form-urlencoded : `MessageSid`, `MessageStatus`, etc.
   */
  @Post('sms-status')
  @HttpCode(204)
  async smsStatus(@Req() req: Request, @Body() body: Record<string, string>): Promise<void> {
    const flat: Record<string, string> = {};
    for (const [k, v] of Object.entries(body ?? {})) {
      flat[k] = typeof v === 'string' ? v : String(v);
    }
    if (!validateTwilioWebhookRequest(this.config, req, flat)) {
      throw new ForbiddenException();
    }
    const sid = flat.MessageSid ?? flat.SmsSid;
    const rawStatus = (flat.MessageStatus ?? '').toLowerCase();
    if (!sid) {
      throw new BadRequestException('MessageSid manquant');
    }
    let next: 'delivered' | 'failed' | 'sent' | null = null;
    if (rawStatus === 'delivered' || rawStatus === 'received') {
      next = 'delivered';
    } else if (
      rawStatus === 'failed' ||
      rawStatus === 'undelivered' ||
      rawStatus === 'canceled'
    ) {
      next = 'failed';
    } else if (rawStatus === 'sent' || rawStatus === 'queued') {
      next = 'sent';
    }
    if (next) {
      await this.outbound.updateStatusByProviderMessageId(sid, next);
    }
  }
}
