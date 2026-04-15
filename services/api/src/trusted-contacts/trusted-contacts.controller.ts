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
import { TrustedContactsService } from './trusted-contacts.service';
import { CreateTrustedContactDto } from './dto/create-trusted-contact.dto';
import { UpdateTrustedContactDto } from './dto/update-trusted-contact.dto';

@Controller('trusted-contacts')
@UseGuards(JwtSupabaseAuthGuard)
export class TrustedContactsController {
  constructor(private readonly service: TrustedContactsService) {}

  private userId(req: Request): string {
    return req.userId!;
  }

  @Post()
  create(@Req() req: Request, @Body() dto: CreateTrustedContactDto) {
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
    @Body() dto: UpdateTrustedContactDto,
  ) {
    return this.service.update(this.userId(req), id, dto);
  }

  @Delete(':id')
  remove(@Req() req: Request, @Param('id', ParseUUIDPipe) id: string) {
    return this.service.remove(this.userId(req), id);
  }
}
