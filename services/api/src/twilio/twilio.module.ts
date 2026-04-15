import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { SupabaseModule } from '../supabase/supabase.module';
import { ArrivalReassuranceSmsService } from './arrival-reassurance-sms.service';
import { EscalationService } from './escalation.service';
import { OutboundMessagesRepository } from './outbound-messages.repository';
import { TwilioSmsService } from './twilio-sms.service';
import { TwilioWebhooksController } from './twilio-webhooks.controller';

@Module({
  imports: [ConfigModule, SupabaseModule],
  controllers: [TwilioWebhooksController],
  providers: [
    TwilioSmsService,
    OutboundMessagesRepository,
    EscalationService,
    ArrivalReassuranceSmsService,
  ],
  exports: [EscalationService, ArrivalReassuranceSmsService, TwilioSmsService],
})
export class TwilioModule {}
