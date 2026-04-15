import { Injectable, UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { createRemoteJWKSet, jwtVerify, type JWTPayload } from 'jose';
import { SupabaseJwtPayload } from './interfaces/supabase-jwt-payload.interface';

@Injectable()
export class SupabaseJwtVerifierService {
  constructor(private readonly config: ConfigService) {}

  /**
   * Vérifie un Bearer JWT Supabase.
   * Priorité : `SUPABASE_JWKS_URI` si défini, sinon `SUPABASE_JWT_SECRET` (HS256).
   */
  async verify(token: string): Promise<SupabaseJwtPayload> {
    const jwksUri = this.config.get<string>('SUPABASE_JWKS_URI');
    const secret = this.config.get<string>('SUPABASE_JWT_SECRET');
    const issuer = this.config.get<string>('SUPABASE_ISSUER');
    const audience = this.config.get<string>('SUPABASE_JWT_AUDIENCE');

    if (!jwksUri && !secret) {
      throw new UnauthorizedException(
        'JWT Supabase non configuré : renseigner SUPABASE_JWT_SECRET (HS256) ou SUPABASE_JWKS_URI (JWKS).',
      );
    }

    const verifyOptions = {
      issuer: issuer || undefined,
      audience: audience || undefined,
    };

    try {
      let payload: JWTPayload;
      if (jwksUri) {
        const jwks = createRemoteJWKSet(new URL(jwksUri));
        ({ payload } = await jwtVerify(token, jwks, verifyOptions));
      } else {
        const key = new TextEncoder().encode(secret);
        ({ payload } = await jwtVerify(token, key, {
          ...verifyOptions,
          algorithms: ['HS256'],
        }));
      }
      return this.toSupabasePayload(payload);
    } catch {
      throw new UnauthorizedException('Jeton invalide ou expiré');
    }
  }

  private toSupabasePayload(payload: JWTPayload): SupabaseJwtPayload {
    if (typeof payload.sub !== 'string' || payload.sub.length === 0) {
      throw new UnauthorizedException('Jeton invalide : claim sub manquant');
    }
    return payload as SupabaseJwtPayload;
  }
}
