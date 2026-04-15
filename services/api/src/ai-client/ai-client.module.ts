import { HttpModule } from '@nestjs/axios';
import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { AiClientService } from './ai-client.service';
import { SimpleCircuitBreaker } from './simple-circuit-breaker';

@Module({
  imports: [HttpModule],
  providers: [
    AiClientService,
    {
      provide: SimpleCircuitBreaker,
      useFactory: (config: ConfigService) => {
        const threshold = parseInt(String(config.get('AI_CIRCUIT_FAILURE_THRESHOLD') ?? '5'), 10);
        const openMs = parseInt(String(config.get('AI_CIRCUIT_OPEN_MS') ?? '30000'), 10);
        const safeThreshold =
          Number.isFinite(threshold) && threshold >= 1 && threshold <= 100 ? threshold : 5;
        const safeOpenMs =
          Number.isFinite(openMs) && openMs >= 1000 && openMs <= 600_000 ? openMs : 30_000;
        return new SimpleCircuitBreaker(safeThreshold, safeOpenMs);
      },
      inject: [ConfigService],
    },
  ],
  exports: [AiClientService],
})
export class AiClientModule {}
