import { ForbiddenException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import type { Request } from 'express';
import { OutboundMessagesRepository } from './outbound-messages.repository';
import { TwilioWebhooksController } from './twilio-webhooks.controller';
import { validateTwilioWebhookRequest } from './twilio-signature';

jest.mock('./twilio-signature', () => ({
  validateTwilioWebhookRequest: jest.fn(),
}));

describe('TwilioWebhooksController', () => {
  const config = { get: jest.fn() } as unknown as ConfigService;
  const outbound = {
    updateStatusByProviderMessageId: jest.fn().mockResolvedValue(1),
  } as unknown as OutboundMessagesRepository;

  const req = {
    originalUrl: '/webhooks/twilio/sms-status',
    headers: {},
  } as Request;

  beforeEach(() => {
    jest.mocked(validateTwilioWebhookRequest).mockReturnValue(true);
    jest.clearAllMocks();
  });

  it('refuse sans signature valide', async () => {
    jest.mocked(validateTwilioWebhookRequest).mockReturnValue(false);
    const ctrl = new TwilioWebhooksController(config, outbound);
    await expect(
      ctrl.smsStatus(req, { MessageSid: 'SM1', MessageStatus: 'delivered' }),
    ).rejects.toThrow(ForbiddenException);
  });

  it('mappe MessageStatus delivered → outbound delivered', async () => {
    const ctrl = new TwilioWebhooksController(config, outbound);
    await ctrl.smsStatus(req, { MessageSid: 'SMxyz', MessageStatus: 'delivered' });
    expect(outbound.updateStatusByProviderMessageId).toHaveBeenCalledWith('SMxyz', 'delivered');
  });

  it('mappe failed / undelivered → failed', async () => {
    const ctrl = new TwilioWebhooksController(config, outbound);
    await ctrl.smsStatus(req, { MessageSid: 'SMf', MessageStatus: 'undelivered' });
    expect(outbound.updateStatusByProviderMessageId).toHaveBeenCalledWith('SMf', 'failed');
  });
});
