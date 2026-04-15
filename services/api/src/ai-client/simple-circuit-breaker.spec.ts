import { ServiceUnavailableException } from '@nestjs/common';
import { SimpleCircuitBreaker } from './simple-circuit-breaker';

describe('SimpleCircuitBreaker', () => {
  afterEach(() => {
    jest.useRealTimers();
  });

  it('ouvre le circuit après le seuil d’échecs consécutifs', () => {
    const b = new SimpleCircuitBreaker(2, 50_000);
    b.recordFailure();
    b.recordFailure();
    expect(b.getStateForTest()).toBe('open');
    expect(() => b.assertClosedOrHalfOpen()).toThrow(ServiceUnavailableException);
  });

  it('repasse en half_open après la fenêtre puis se ferme au succès', () => {
    jest.useFakeTimers();
    const b = new SimpleCircuitBreaker(1, 1000);
    b.recordFailure();
    expect(b.getStateForTest()).toBe('open');
    expect(() => b.assertClosedOrHalfOpen()).toThrow(ServiceUnavailableException);
    jest.advanceTimersByTime(1000);
    b.assertClosedOrHalfOpen();
    expect(b.getStateForTest()).toBe('half_open');
    b.recordSuccess();
    expect(b.getStateForTest()).toBe('closed');
    jest.useRealTimers();
  });
});
