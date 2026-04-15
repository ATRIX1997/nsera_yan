import { Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Cron, CronExpression } from '@nestjs/schedule';
import { SafetyTimerService } from './safety-timer.service';

/**
 * Détection périodique côté serveur (complément aux heartbeats client).
 * Désactivable : `NSERA_SAFETY_CRON_ENABLED=false` (ex. tests e2e).
 */
@Injectable()
export class TripSafetyScheduler {
  private readonly log = new Logger(TripSafetyScheduler.name);

  constructor(
    private readonly config: ConfigService,
    private readonly safety: SafetyTimerService,
  ) {}

  @Cron(CronExpression.EVERY_30_SECONDS)
  async runSafetyPasses(): Promise<void> {
    const enabled = this.config.get<string>('NSERA_SAFETY_CRON_ENABLED', 'true');
    if (enabled === 'false') {
      return;
    }
    try {
      await this.safety.processDueSafetyTransitions();
    } catch (e) {
      this.log.warn(`Safety pass error: ${e instanceof Error ? e.message : e}`);
    }
  }
}
