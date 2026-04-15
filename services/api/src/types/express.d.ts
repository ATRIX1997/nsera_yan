import type { SupabaseJwtPayload } from '../auth/interfaces/supabase-jwt-payload.interface';

declare global {
  namespace Express {
    interface Request {
      /** Identifiant utilisateur (`sub` du JWT), renseigné par `JwtSupabaseAuthGuard`. */
      userId?: string;
      /** Payload JWT complet après vérification. */
      supabaseUser?: SupabaseJwtPayload;
    }
  }
}

export {};
