import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { DevicesModule } from '../devices/devices.module';
import { FcmSenderService } from './fcm-sender.service';
import { TripSafetyPushNotifier } from './trip-safety-push.notifier';

@Module({
  imports: [ConfigModule, DevicesModule],
  providers: [FcmSenderService, TripSafetyPushNotifier],
  exports: [FcmSenderService, TripSafetyPushNotifier],
})
export class NotificationsModule {}
