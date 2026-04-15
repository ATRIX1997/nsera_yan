import { Injectable } from '@nestjs/common';

export const CLOCK = Symbol('CLOCK');

/** Horloge injectable (tests : fake / Jest fake timers). */
export interface Clock {
  now(): Date;
}

@Injectable()
export class SystemClock implements Clock {
  now(): Date {
    return new Date();
  }
}
