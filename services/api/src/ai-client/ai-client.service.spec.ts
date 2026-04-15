import { GatewayTimeoutException, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { HttpService } from '@nestjs/axios';
import { Test, TestingModule } from '@nestjs/testing';
import { AxiosError } from 'axios';
import { of, throwError } from 'rxjs';
import { AiClientService } from './ai-client.service';
import { SimpleCircuitBreaker } from './simple-circuit-breaker';

function axiosTimeoutError(): AxiosError {
  const err = new AxiosError('timeout');
  err.code = 'ECONNABORTED';
  return err;
}

function axiosNetworkError(): AxiosError {
  const err = new AxiosError('Network Error');
  err.code = 'ERR_NETWORK';
  return err;
}

describe('AiClientService', () => {
  let service: AiClientService;
  let httpPost: jest.Mock;
  let configGet: jest.Mock;

  async function compileService(breaker: SimpleCircuitBreaker) {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AiClientService,
        { provide: HttpService, useValue: { post: httpPost } },
        { provide: ConfigService, useValue: { get: configGet } },
        { provide: SimpleCircuitBreaker, useValue: breaker },
      ],
    }).compile();
    service = module.get(AiClientService);
  }

  beforeEach(async () => {
    httpPost = jest.fn();
    configGet = jest.fn((key: string) => {
      const map: Record<string, string> = {
        AI_SERVICE_URL: 'http://ai.test',
        AI_HTTP_TIMEOUT_MS: '5000',
        AI_HTTP_MAX_RETRIES: '2',
      };
      return map[key];
    });
    await compileService(new SimpleCircuitBreaker(5, 60_000));
  });

  it('refineEta retourne les données typées du microservice', async () => {
    httpPost.mockReturnValue(
      of({
        data: { etaMinutes: 18, confidence: 0.82 },
        status: 200,
        statusText: 'OK',
        headers: {},
        config: {},
      }),
    );
    const res = await service.refineEta({
      tripId: 't1',
      origin: { lat: 1, lng: 2 },
      destination: { lat: 3, lng: 4 },
      startedAt: new Date().toISOString(),
    });
    expect(res).toEqual({ etaMinutes: 18, confidence: 0.82 });
    expect(httpPost).toHaveBeenCalledWith(
      'http://ai.test/v1/eta/refine',
      expect.any(Object),
      expect.objectContaining({ timeout: 5000 }),
    );
  });

  it('réessaie sur erreur réseau puis réussit', async () => {
    httpPost.mockReturnValueOnce(throwError(() => axiosNetworkError())).mockReturnValue(
      of({
        data: { score: 0.1, reasons: ['ok'] },
        status: 200,
        statusText: 'OK',
        headers: {},
        config: {},
      }),
    );
    const res = await service.evaluateAnomalies({
      points: [{ at: new Date().toISOString(), lat: 0, lng: 0 }],
    });
    expect(res.score).toBe(0.1);
    expect(httpPost).toHaveBeenCalledTimes(2);
  });

  it('propage GatewayTimeoutException après timeout Axios', async () => {
    httpPost.mockReturnValue(throwError(() => axiosTimeoutError()));
    await expect(
      service.refineEta({
        tripId: 't1',
        origin: { lat: 0, lng: 0 },
        destination: { lat: 1, lng: 1 },
        startedAt: new Date().toISOString(),
      }),
    ).rejects.toBeInstanceOf(GatewayTimeoutException);
  });

  it('ouvre le circuit après échecs répétés puis refuse avant HTTP', async () => {
    configGet.mockImplementation((key: string) => {
      const map: Record<string, string> = {
        AI_SERVICE_URL: 'http://ai.test',
        AI_HTTP_MAX_RETRIES: '0',
        AI_HTTP_TIMEOUT_MS: '1000',
      };
      return map[key];
    });
    httpPost.mockReturnValue(throwError(() => axiosNetworkError()));
    const breaker = new SimpleCircuitBreaker(2, 60_000);
    await compileService(breaker);

    await expect(service.evaluateAnomalies({ points: [] })).rejects.toBeInstanceOf(Error);
    await expect(service.evaluateAnomalies({ points: [] })).rejects.toBeInstanceOf(Error);
    expect(breaker.getStateForTest()).toBe('open');

    await expect(service.evaluateAnomalies({ points: [] })).rejects.toBeInstanceOf(
      ServiceUnavailableException,
    );
    expect(httpPost).toHaveBeenCalledTimes(2);
  });
});
