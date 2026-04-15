import { UnauthorizedException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Test, TestingModule } from '@nestjs/testing';
import { SignJWT } from 'jose';
import { SupabaseJwtVerifierService } from './supabase-jwt-verifier.service';

describe('SupabaseJwtVerifierService', () => {
  const secret = 'unit-test-jwt-secret-min-32-chars!!';

  async function signToken(payload: Record<string, unknown>): Promise<string> {
    return new SignJWT(payload)
      .setProtectedHeader({ alg: 'HS256' })
      .setIssuedAt()
      .setExpirationTime('1h')
      .sign(new TextEncoder().encode(secret));
  }

  async function createService(
    config: Record<string, string | undefined>,
  ): Promise<SupabaseJwtVerifierService> {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        SupabaseJwtVerifierService,
        {
          provide: ConfigService,
          useValue: {
            get: <T = string>(key: string): T | undefined => config[key] as T | undefined,
          },
        },
      ],
    }).compile();
    return module.get(SupabaseJwtVerifierService);
  }

  it('rejette si ni secret ni JWKS', async () => {
    const service = await createService({});
    await expect(service.verify('any')).rejects.toThrow(UnauthorizedException);
  });

  it('accepte un JWT HS256 signé avec le secret configuré', async () => {
    const token = await signToken({
      sub: '11111111-1111-1111-1111-111111111111',
      role: 'authenticated',
    });
    const service = await createService({ SUPABASE_JWT_SECRET: secret });
    const payload = await service.verify(token);
    expect(payload.sub).toBe('11111111-1111-1111-1111-111111111111');
    expect(payload.role).toBe('authenticated');
  });

  it('rejette un jeton mal formé', async () => {
    const service = await createService({ SUPABASE_JWT_SECRET: secret });
    await expect(service.verify('not-a-jwt')).rejects.toThrow(UnauthorizedException);
  });
});
