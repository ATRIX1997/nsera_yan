import { ExecutionContext, UnauthorizedException } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import type { Request } from 'express';
import { JwtSupabaseAuthGuard } from './jwt-supabase-auth.guard';
import { SupabaseJwtVerifierService } from '../supabase-jwt-verifier.service';
import type { SupabaseJwtPayload } from '../interfaces/supabase-jwt-payload.interface';

describe('JwtSupabaseAuthGuard', () => {
  let guard: JwtSupabaseAuthGuard;
  let verifier: jest.Mocked<Pick<SupabaseJwtVerifierService, 'verify'>>;

  beforeEach(async () => {
    verifier = { verify: jest.fn() };
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        JwtSupabaseAuthGuard,
        {
          provide: SupabaseJwtVerifierService,
          useValue: verifier,
        },
      ],
    }).compile();
    guard = module.get(JwtSupabaseAuthGuard);
  });

  function createContext(req: Partial<Request>): ExecutionContext {
    return {
      switchToHttp: () => ({
        getRequest: () => req as Request,
      }),
    } as ExecutionContext;
  }

  it('refuse sans Authorization', async () => {
    await expect(guard.canActivate(createContext({ headers: {} }))).rejects.toThrow(
      UnauthorizedException,
    );
  });

  it('attache userId (= sub) et supabaseUser après vérification', async () => {
    const payload: SupabaseJwtPayload = {
      sub: '22222222-2222-2222-2222-222222222222',
    };
    verifier.verify.mockResolvedValue(payload);
    const req: Partial<Request> = {
      headers: { authorization: 'Bearer valid.token' },
    };
    await expect(guard.canActivate(createContext(req))).resolves.toBe(true);
    expect(req.userId).toBe(payload.sub);
    expect(req.supabaseUser).toEqual(payload);
    expect(verifier.verify).toHaveBeenCalledWith('valid.token');
  });
});
