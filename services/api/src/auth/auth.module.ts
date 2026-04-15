import { Module } from '@nestjs/common';
import { JwtSupabaseAuthGuard } from './guards/jwt-supabase-auth.guard';
import { SupabaseJwtVerifierService } from './supabase-jwt-verifier.service';

@Module({
  providers: [SupabaseJwtVerifierService, JwtSupabaseAuthGuard],
  exports: [SupabaseJwtVerifierService, JwtSupabaseAuthGuard],
})
export class AuthModule {}
