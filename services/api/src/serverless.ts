/**
 * Bootstrap Nest sans écoute HTTP — pour enrobage futur (AWS Lambda + API Gateway, Function URL, etc.).
 *
 * Exemple d’intégration (à ajouter au moment du déploiement) :
 * - `@codegenie/serverless-express` ou `@vendia/serverless-express` pour adapter l’app Express sous-jacente.
 * - Cache du handler « warm » pour réutiliser l’instance Nest entre invocations.
 *
 * Voir README : section « Déploiement AWS Lambda ».
 */
import type { INestApplication } from '@nestjs/common';
import { createNestApplication } from './bootstrap/create-app';

export async function createApplicationForServerless(): Promise<INestApplication> {
  const app = await createNestApplication();
  await app.init();
  return app;
}
