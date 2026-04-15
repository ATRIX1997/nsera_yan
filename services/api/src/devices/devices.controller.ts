import {
  Body,
  Controller,
  Delete,
  HttpCode,
  HttpStatus,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import type { Request } from 'express';
import { JwtSupabaseAuthGuard } from '../auth/guards/jwt-supabase-auth.guard';
import { DeleteFcmTokenDto } from './dto/delete-fcm-token.dto';
import { RegisterFcmTokenDto } from './dto/register-fcm-token.dto';
import { DevicesService } from './devices.service';

@Controller('devices')
@UseGuards(JwtSupabaseAuthGuard)
export class DevicesController {
  constructor(private readonly service: DevicesService) {}

  private userId(req: Request): string {
    return req.userId!;
  }

  @Post('fcm-token')
  @HttpCode(HttpStatus.CREATED)
  registerFcmToken(@Req() req: Request, @Body() dto: RegisterFcmTokenDto) {
    return this.service.registerFcmToken(this.userId(req), dto.token, dto.platform);
  }

  @Delete('fcm-token')
  @HttpCode(HttpStatus.NO_CONTENT)
  async unregisterFcmToken(@Req() req: Request, @Body() dto: DeleteFcmTokenDto) {
    await this.service.unregisterFcmToken(this.userId(req), dto.token);
  }
}
