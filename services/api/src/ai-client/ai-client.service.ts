import {
  BadGatewayException,
  GatewayTimeoutException,
  Injectable,
  ServiceUnavailableException,
} from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { HttpService } from '@nestjs/axios';
import axios, { AxiosError } from 'axios';
import { firstValueFrom } from 'rxjs';
import { SimpleCircuitBreaker } from './simple-circuit-breaker';
import type { AnomalyEvaluateRequestDto, AnomalyEvaluateResponseDto } from './types/anomaly.types';
import type { EtaRefineRequestDto, EtaRefineResponseDto } from './types/eta-refine.types';

function sleep(ms: number): Promise<void> {
  return new Promise((resolve) => setTimeout(resolve, ms));
}

function isRetriableAxiosError(error: unknown): boolean {
  if (!axios.isAxiosError(error)) {
    return false;
  }
  const ax = error as AxiosError;
  if (ax.code === 'ECONNABORTED') {
    return true;
  }
  if (!ax.response) {
    return true;
  }
  const status = ax.response.status;
  return status >= 500 || status === 408;
}

/** Erreurs qui font grimper le circuit breaker (pas les 4xx « métier » côté IA). */
function shouldTripCircuit(error: unknown): boolean {
  if (!axios.isAxiosError(error)) {
    return true;
  }
  const ax = error as AxiosError;
  if (ax.code === 'ECONNABORTED') {
    return true;
  }
  if (!ax.response) {
    return true;
  }
  return ax.response.status >= 500 || ax.response.status === 408;
}

@Injectable()
export class AiClientService {
  constructor(
    private readonly http: HttpService,
    private readonly config: ConfigService,
    private readonly circuit: SimpleCircuitBreaker,
  ) {}

  async refineEta(payload: EtaRefineRequestDto): Promise<EtaRefineResponseDto> {
    return this.postJson<EtaRefineResponseDto>('/v1/eta/refine', payload);
  }

  async evaluateAnomalies(payload: AnomalyEvaluateRequestDto): Promise<AnomalyEvaluateResponseDto> {
    return this.postJson<AnomalyEvaluateResponseDto>('/v1/anomalies/evaluate', payload);
  }

  private get baseUrl(): string {
    const raw = this.config.get<string>('AI_SERVICE_URL');
    if (!raw?.trim()) {
      throw new ServiceUnavailableException(
        'AI_SERVICE_URL non configuré : impossible d’appeler le microservice IA.',
      );
    }
    return raw.replace(/\/$/, '');
  }

  private get timeoutMs(): number {
    return this.parsePositiveInt('AI_HTTP_TIMEOUT_MS', 8000, 1, 120_000);
  }

  private get maxRetries(): number {
    return this.parsePositiveInt('AI_HTTP_MAX_RETRIES', 2, 0, 5);
  }

  private async postJson<T>(path: string, body: unknown): Promise<T> {
    this.circuit.assertClosedOrHalfOpen();
    const url = `${this.baseUrl}${path}`;
    let lastError: unknown;

    for (let attempt = 0; attempt <= this.maxRetries; attempt += 1) {
      try {
        const response = await firstValueFrom(
          this.http.post<T>(url, body, {
            timeout: this.timeoutMs,
            headers: { 'Content-Type': 'application/json' },
            validateStatus: (status) => status >= 200 && status < 300,
          }),
        );
        this.circuit.recordSuccess();
        return response.data;
      } catch (err) {
        lastError = err;
        const canRetry = isRetriableAxiosError(err) && attempt < this.maxRetries;
        if (!canRetry) {
          break;
        }
        await sleep(100 * (attempt + 1));
      }
    }

    if (lastError !== undefined && shouldTripCircuit(lastError)) {
      this.circuit.recordFailure();
    }
    this.throwMappedClientError(lastError);
  }

  private throwMappedClientError(error: unknown): never {
    if (error === undefined) {
      throw new BadGatewayException('Erreur inattendue lors de l’appel au microservice IA');
    }
    if (axios.isAxiosError(error)) {
      const ax = error as AxiosError;
      if (ax.code === 'ECONNABORTED') {
        throw new GatewayTimeoutException('Délai dépassé lors de l’appel au microservice IA');
      }
      if (!ax.response) {
        throw new BadGatewayException('Microservice IA injoignable (réseau ou DNS)');
      }
      const status = ax.response.status;
      const detail =
        typeof ax.response.data === 'string' ? ax.response.data : JSON.stringify(ax.response.data);
      if (status >= 500) {
        throw new BadGatewayException(`Microservice IA en erreur (${status}): ${detail}`);
      }
      throw new BadGatewayException(`Microservice IA a rejeté la requête (${status}): ${detail}`);
    }
    if (error instanceof Error) {
      throw error;
    }
    throw new BadGatewayException('Erreur inconnue lors de l’appel au microservice IA');
  }

  private parsePositiveInt(key: string, fallback: number, min: number, max: number): number {
    const raw = this.config.get<string | number>(key);
    if (raw === undefined || raw === null || raw === '') {
      return fallback;
    }
    const n = typeof raw === 'number' ? raw : parseInt(String(raw), 10);
    if (!Number.isFinite(n) || n < min || n > max) {
      return fallback;
    }
    return n;
  }
}
