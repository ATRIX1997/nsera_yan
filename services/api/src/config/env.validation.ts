import { instanceToPlain, plainToInstance } from 'class-transformer';
import {
  IsEnum,
  IsNumber,
  IsOptional,
  IsString,
  IsUrl,
  Max,
  Min,
  validateSync,
} from 'class-validator';

export enum NodeEnv {
  Development = 'development',
  Production = 'production',
  Test = 'test',
}

/**
 * Variables d’environnement typées et validées au démarrage.
 * Les clés absentes de cette classe restent disponibles via ConfigService
 * grâce au merge avec `config` brut dans `validate()`.
 */
export class EnvironmentVariables {
  @IsOptional()
  @IsNumber()
  @Min(1)
  @Max(65535)
  PORT?: number;

  @IsOptional()
  @IsEnum(NodeEnv)
  NODE_ENV?: NodeEnv;

  @IsOptional()
  @IsString()
  AI_SERVICE_URL?: string;

  /** Secret JWT projet Supabase (HS256, onglet JWT du dashboard). */
  @IsOptional()
  @IsString()
  SUPABASE_JWT_SECRET?: string;

  /** Ex. https://<ref>.supabase.co/auth/v1/.well-known/jwks.json */
  @IsOptional()
  @IsUrl({ require_tld: false })
  SUPABASE_JWKS_URI?: string;

  /** Ex. https://<ref>.supabase.co/auth/v1 */
  @IsOptional()
  @IsUrl({ require_tld: false })
  SUPABASE_ISSUER?: string;

  /** Audience attendue (souvent `authenticated`). */
  @IsOptional()
  @IsString()
  SUPABASE_JWT_AUDIENCE?: string;

  /** URL Data API Supabase (serveur uniquement pour la clé service_role). */
  @IsUrl({ require_tld: false })
  SUPABASE_URL!: string;

  /**
   * Clé service_role : accès serveur uniquement, jamais dans le mobile / le front public.
   */
  @IsString()
  SUPABASE_SERVICE_ROLE_KEY!: string;

  /** Durée de trajet par défaut (minutes) pour `expected_arrival_at` si le client ne fournit pas d’ETA. */
  @IsOptional()
  @IsNumber()
  @Min(1)
  @Max(24 * 60)
  NSERA_DEFAULT_TRAVEL_MINUTES?: number;

  /** `false` pour désactiver le cron safety (tests e2e, dev ciblé). */
  @IsOptional()
  @IsString()
  NSERA_SAFETY_CRON_ENABLED?: string;

  /**
   * Chemin absolu vers le JSON compte de service Firebase (FCM côté serveur).
   * Si absent, les push « safety check-in » sont journalisés mais non envoyés.
   */
  @IsOptional()
  @IsString()
  GOOGLE_APPLICATION_CREDENTIALS?: string;

  /** Twilio Programmable SMS (optionnel en dev — stub sinon). */
  @IsOptional()
  @IsString()
  TWILIO_ACCOUNT_SID?: string;

  @IsOptional()
  @IsString()
  TWILIO_AUTH_TOKEN?: string;

  /** Expéditeur SMS E.164. Alias historique : `TWILIO_PHONE_NUMBER`. */
  @IsOptional()
  @IsString()
  TWILIO_FROM_NUMBER?: string;

  @IsOptional()
  @IsString()
  TWILIO_PHONE_NUMBER?: string;

  /**
   * URL publique de l’API sans chemin final (ex. https://api.example.com).
   * Requise pour valider `X-Twilio-Signature` et pour `StatusCallback` SMS.
   */
  @IsOptional()
  @IsUrl({ require_tld: false })
  NSERA_PUBLIC_URL?: string;

  /** TODO voix : URL TwiML hébergée pour Programmable Voice (non branché en MVP). */
  @IsOptional()
  @IsUrl({ require_tld: false })
  TWILIO_VOICE_TWIML_URL?: string;
}

export function validateEnv(config: Record<string, unknown>): Record<string, unknown> {
  const validated = plainToInstance(EnvironmentVariables, config, {
    enableImplicitConversion: true,
  });
  const errors = validateSync(validated, {
    skipMissingProperties: false,
    forbidUnknownValues: false,
  });
  if (errors.length > 0) {
    const messages = errors.map(
      (e) => `${e.property}: ${Object.values(e.constraints ?? {}).join(', ')}`,
    );
    throw new Error(`Configuration environnement invalide: ${messages.join('; ')}`);
  }
  return {
    ...config,
    ...instanceToPlain(validated),
  };
}
