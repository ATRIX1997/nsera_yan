import { Module } from '@nestjs/common';
import { AiClientModule } from '../ai-client/ai-client.module';
import { AuthModule } from '../auth/auth.module';
import { NotificationsModule } from '../notifications/notifications.module';
import { SystemClock, CLOCK } from '../common/clock';
import { TwilioModule } from '../twilio/twilio.module';
import { SafetyTimerService } from './safety-timer.service';
import { TripSafetyScheduler } from './trip-safety.scheduler';
import { TripsController } from './trips.controller';
import { TripStateService } from './trip-state.service';
import { TripsEtaService } from './trips-eta.service';
import { TripsService } from './trips.service';

@Module({
  imports: [AuthModule, AiClientModule, NotificationsModule, TwilioModule],
  controllers: [TripsController],
  providers: [
    TripsService,
    TripStateService,
    TripsEtaService,
    SafetyTimerService,
    TripSafetyScheduler,
    SystemClock,
    { provide: CLOCK, useExisting: SystemClock },
  ],
})
export class TripsModule {}
