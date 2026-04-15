import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import axios from 'axios';

export type TwilioSendSmsResult =
  | { ok: true; messageSid: string }
  | { ok: false; error: string };

/**
 * Envoi SMS via l’API REST Twilio (HTTP). Sans SID/token/from : log stub uniquement.
 */
@Injectable()
export class TwilioSmsService {
  private readonly log = new Logger(TwilioSmsService.name);

  constructor(private readonly config: ConfigService) {}

  private get credentials(): { sid: string; token: string; from: string } | null {
    const sid = this.config.get<string>('TWILIO_ACCOUNT_SID')?.trim() ?? '';
    const token = this.config.get<string>('TWILIO_AUTH_TOKEN')?.trim() ?? '';
    const from =
      this.config.get<string>('TWILIO_FROM_NUMBER')?.trim() ||
      this.config.get<string>('TWILIO_PHONE_NUMBER')?.trim() ||
      '';
    if (!sid || !token || !from) {
      return null;
    }
    return { sid, token, from };
  }

  getStatusCallbackUrl(): string | null {
    const base = this.config.get<string>('NSERA_PUBLIC_URL')?.trim().replace(/\/$/, '') ?? '';
    if (!base) {
      return null;
    }
    return `${base}/webhooks/twilio/sms-status`;
  }

  async sendSms(toE164: string, body: string): Promise<TwilioSendSmsResult> {
    const cred = this.credentials;
    const statusCallback = this.getStatusCallbackUrl();
    if (!cred) {
      this.log.warn(`Twilio SMS [stub] to=${toE164} — ${body.slice(0, 80)}…`);
      return { ok: false, error: 'twilio_not_configured' };
    }
    const params = new URLSearchParams();
    params.set('To', toE164);
    params.set('From', cred.from);
    params.set('Body', body);
    if (statusCallback) {
      params.set('StatusCallback', statusCallback);
    }
    const url = `https://api.twilio.com/2010-04-01/Accounts/${cred.sid}/Messages.json`;
    const auth = Buffer.from(`${cred.sid}:${cred.token}`).toString('base64');
    try {
      const res = await axios.post<{ sid?: string }>(url, params.toString(), {
        headers: {
          Authorization: `Basic ${auth}`,
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        timeout: 15_000,
      });
      const sid = res.data?.sid;
      if (!sid) {
        return { ok: false, error: 'no_sid_in_response' };
      }
      return { ok: true, messageSid: sid };
    } catch (e: unknown) {
      const msg = axios.isAxiosError(e)
        ? `${e.response?.status} ${JSON.stringify(e.response?.data)}`
        : String(e);
      this.log.warn(`Twilio SMS erreur: ${msg}`);
      return { ok: false, error: msg };
    }
  }
}
