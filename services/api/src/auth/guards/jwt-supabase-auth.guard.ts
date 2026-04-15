import { CanActivate, ExecutionContext, Injectable, UnauthorizedException } from '@nestjs/common';
import type { Request } from 'express';
import { SupabaseJwtVerifierService } from '../supabase-jwt-verifier.service';

/**
 * Valide le Bearer JWT Supabase (signature, exp, audience/issuer si configurés).
 * Renseigne `request.userId` (= `sub`, identifiant utilisateur) et `request.supabaseUser` (payload).
 */
@Injectable()
export class JwtSupabaseAuthGuard implements CanActivate {
  constructor(private readonly verifier: SupabaseJwtVerifierService) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const request = context.switchToHttp().getRequest<Request>();
    const token = this.extractBearerToken(request.headers.authorization);
    if (!token) {
      throw new UnauthorizedException('En-tête Authorization Bearer manquant');
    }
    const payload = await this.verifier.verify(token);
    request.userId = payload.sub;
    request.supabaseUser = payload;
    return true;
  }

  private extractBearerToken(authorization?: string): string | null {
    if (!authorization || typeof authorization !== 'string') {
      return null;
    }
    const [scheme, raw] = authorization.split(' ');
    if (!scheme || !raw || scheme.toLowerCase() !== 'bearer') {
      return null;
    }
    return raw.trim() || null;
  }
}
