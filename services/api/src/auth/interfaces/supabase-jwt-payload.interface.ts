/**
 * Claims typiques d’un access token Supabase (JWT utilisateur).
 * Réf. : https://supabase.com/docs/guides/auth/jwt-fields
 *
 * Champs fréquents :
 * - `sub` : UUID utilisateur (obligatoire côté API une fois le token vérifié)
 * - `email` : e-mail si session liée à un provider mot de passe / OAuth
 * - `phone` : téléphone si applicable
 * - `role` : rôle Postgres (`authenticated`, `anon`, `service_role` selon le type de JWT)
 * - `aud` : audience (`authenticated` pour les utilisateurs connectés)
 * - `iss` : émetteur (URL Auth du projet, ex. https://&lt;ref&gt;.supabase.co/auth/v1)
 * - `exp` / `iat` : expiration et émission (Unix seconds)
 * - `session_id` : identifiant de session (si présent)
 * - `aal` : niveau d’assurance d’authentification
 * - `app_metadata` / `user_metadata` : métadonnées JSON (structure libre côté produit)
 * - `is_anonymous` : session anonyme si applicable
 *
 * Le guard / service vérifient la signature et l’expiration via `jose` ; ce type décrit
 * le payload **après** vérification réussie.
 */
export interface SupabaseJwtPayload {
  sub: string;
  email?: string;
  phone?: string;
  role?: string;
  aud?: string | string[];
  iss?: string;
  exp?: number;
  iat?: number;
  session_id?: string;
  aal?: string;
  amr?: unknown;
  app_metadata?: Record<string, unknown>;
  user_metadata?: Record<string, unknown>;
  is_anonymous?: boolean;
  [key: string]: unknown;
}
