import { ServiceUnavailableException } from '@nestjs/common';

type BreakerState = 'closed' | 'open' | 'half_open';

/**
 * Circuit breaker minimal (seuil d’échecs consécutifs puis fenêtre ouverte).
 */
export class SimpleCircuitBreaker {
  private failures = 0;
  private state: BreakerState = 'closed';
  private openedAt = 0;

  constructor(
    private readonly failureThreshold: number,
    private readonly openDurationMs: number,
  ) {}

  /** À appeler avant chaque requête sortante. */
  assertClosedOrHalfOpen(): void {
    const now = Date.now();
    if (this.state === 'open') {
      if (now - this.openedAt >= this.openDurationMs) {
        this.state = 'half_open';
        return;
      }
      throw new ServiceUnavailableException(
        'Microservice IA indisponible (circuit ouvert). Réessayez plus tard.',
      );
    }
  }

  recordSuccess(): void {
    this.failures = 0;
    this.state = 'closed';
  }

  recordFailure(): void {
    if (this.state === 'half_open') {
      this.openCircuit();
      return;
    }
    this.failures += 1;
    if (this.failures >= this.failureThreshold) {
      this.openCircuit();
    }
  }

  /** Exposé pour les tests. */
  getStateForTest(): BreakerState {
    return this.state;
  }

  private openCircuit(): void {
    this.state = 'open';
    this.openedAt = Date.now();
    this.failures = 0;
  }
}
