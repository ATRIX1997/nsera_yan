import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Query,
  Req,
  UseGuards,
} from '@nestjs/common';
import type { Request } from 'express';
import { JwtSupabaseAuthGuard } from '../auth/guards/jwt-supabase-auth.guard';
import { AckArrivalDto } from './dto/ack-arrival.dto';
import { ConfirmSafeDto } from './dto/confirm-safe.dto';
import { CreateTripDto } from './dto/create-trip.dto';
import { ListTripsQueryDto } from './dto/list-trips-query.dto';
import { PatchTripDto } from './dto/patch-trip.dto';
import { TripHeartbeatDto } from './dto/trip-heartbeat.dto';
import { TripsService } from './trips.service';

@Controller('trips')
@UseGuards(JwtSupabaseAuthGuard)
export class TripsController {
  constructor(private readonly service: TripsService) {}

  private userId(req: Request): string {
    return req.userId!;
  }

  @Post()
  create(@Req() req: Request, @Body() dto: CreateTripDto) {
    return this.service.create(this.userId(req), dto);
  }

  /** Trajet en cours s’il existe (0 ou 1). */
  @Get('active')
  getActive(@Req() req: Request) {
    return this.service.findActive(this.userId(req));
  }

  /** Historique paginé (`limit` ≤ 100, `offset`). */
  @Get()
  list(@Req() req: Request, @Query() query: ListTripsQueryDto) {
    return this.service.findHistoryPage(this.userId(req), {
      limit: query.limit,
      offset: query.offset,
    });
  }

  @Get(':id')
  findOne(@Req() req: Request, @Param('id', ParseUUIDPipe) id: string) {
    return this.service.findOne(this.userId(req), id);
  }

  /** Heartbeat : relance la détection ETA / escalade sur ce trajet. */
  @Post(':id/heartbeat')
  @HttpCode(HttpStatus.OK)
  heartbeat(
    @Req() req: Request,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: TripHeartbeatDto,
  ) {
    return this.service.heartbeat(this.userId(req), id, dto);
  }

  /**
   * Accusé « je vais bien » : sortie d’alerte vers `active`, ou décalage d’ETA si `active` en retard.
   * Voir README (règles détaillées).
   */
  @Post(':id/ack-arrival')
  @HttpCode(HttpStatus.OK)
  ackArrival(
    @Req() req: Request,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: AckArrivalDto,
  ) {
    return this.service.ackArrival(this.userId(req), id, dto);
  }

  /** Confirmation proactive sans alerte (trajet `active`). */
  @Post(':id/confirm-safe')
  @HttpCode(HttpStatus.OK)
  confirmSafe(
    @Req() req: Request,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: ConfirmSafeDto,
  ) {
    return this.service.confirmSafe(this.userId(req), id, dto);
  }

  /** Transitions contrôlées : `cancel`, `enter_alert_pending`, `enter_alert_sent`. */
  @Patch(':id')
  applyPatch(
    @Req() req: Request,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: PatchTripDto,
  ) {
    return this.service.applyPatch(this.userId(req), id, dto);
  }

  @Post(':id/complete')
  @HttpCode(HttpStatus.OK)
  confirmArrival(@Req() req: Request, @Param('id', ParseUUIDPipe) id: string) {
    return this.service.confirmArrival(this.userId(req), id);
  }
}
