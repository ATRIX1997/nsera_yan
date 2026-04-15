import { ConfigService } from '@nestjs/config';
import type { Request } from 'express';
import twilio from 'twilio';

/**
 * Valide `X-Twilio-Signature` pour un webhook `application/x-www-form-urlencoded`.
 * `NSERA_PUBLIC_URL` doit être l’URL publique de l’API (sans chemin), ex. https://api.example.com
 */
export function validateTwilioWebhookRequest(
  config: ConfigService,
  req: Request,
  body: Record<string, string>,
): boolean {
  const token = config.get<string>('TWILIO_AUTH_TOKEN')?.trim() ?? '';
  const signature = req.headers['x-twilio-signature'];
  if (!token || typeof signature !== 'string') {
    return false;
  }
  const base = config.get<string>('NSERA_PUBLIC_URL')?.trim().replace(/\/$/, '') ?? '';
  if (!base) {
    return false;
  }
  const fullUrl = `${base}${req.originalUrl}`;
  return twilio.validateRequest(token, signature, fullUrl, body);
}
