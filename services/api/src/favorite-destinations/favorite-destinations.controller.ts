import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  ParseUUIDPipe,
  Patch,
  Post,
  Req,
  UseGuards,
} from '@nestjs/common';
import type { Request } from 'express';
import { JwtSupabaseAuthGuard } from '../auth/guards/jwt-supabase-auth.guard';
import { FavoriteDestinationsService } from './favorite-destinations.service';
import { CreateFavoriteDestinationDto } from './dto/create-favorite-destination.dto';
import { UpdateFavoriteDestinationDto } from './dto/update-favorite-destination.dto';

@Controller('favorite-destinations')
@UseGuards(JwtSupabaseAuthGuard)
export class FavoriteDestinationsController {
  constructor(private readonly service: FavoriteDestinationsService) {}

  private userId(req: Request): string {
    return req.userId!;
  }

  @Post()
  create(@Req() req: Request, @Body() dto: CreateFavoriteDestinationDto) {
    return this.service.create(this.userId(req), dto);
  }

  @Get()
  findAll(@Req() req: Request) {
    return this.service.findAll(this.userId(req));
  }

  @Get(':id')
  findOne(@Req() req: Request, @Param('id', ParseUUIDPipe) id: string) {
    return this.service.findOne(this.userId(req), id);
  }

  @Patch(':id')
  update(
    @Req() req: Request,
    @Param('id', ParseUUIDPipe) id: string,
    @Body() dto: UpdateFavoriteDestinationDto,
  ) {
    return this.service.update(this.userId(req), id, dto);
  }

  @Delete(':id')
  remove(@Req() req: Request, @Param('id', ParseUUIDPipe) id: string) {
    return this.service.remove(this.userId(req), id);
  }
}
