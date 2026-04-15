import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { TrustedContactsController } from './trusted-contacts.controller';
import { TrustedContactsService } from './trusted-contacts.service';

@Module({
  imports: [AuthModule],
  controllers: [TrustedContactsController],
  providers: [TrustedContactsService],
})
export class TrustedContactsModule {}
