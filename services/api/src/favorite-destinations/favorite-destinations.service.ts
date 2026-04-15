import { Inject, Injectable, NotFoundException } from '@nestjs/common';
import { FavoriteDestination } from '../mvp/domain/favorite-destination.entity';
import type { FavoriteDestinationsRepository } from '../mvp/repositories/favorite-destinations.repository';
import { FAVORITE_DESTINATIONS_REPOSITORY } from '../mvp/repositories/repository.tokens';
import { CreateFavoriteDestinationDto } from './dto/create-favorite-destination.dto';
import { UpdateFavoriteDestinationDto } from './dto/update-favorite-destination.dto';

@Injectable()
export class FavoriteDestinationsService {
  constructor(
    @Inject(FAVORITE_DESTINATIONS_REPOSITORY)
    private readonly repo: FavoriteDestinationsRepository,
  ) {}

  create(userId: string, dto: CreateFavoriteDestinationDto): Promise<FavoriteDestination> {
    return this.repo.create(userId, dto);
  }

  async findAll(userId: string): Promise<FavoriteDestination[]> {
    return this.repo.findAllByUser(userId);
  }

  async findOne(userId: string, id: string): Promise<FavoriteDestination> {
    const row = await this.repo.findById(userId, id);
    if (!row) {
      throw new NotFoundException('Destination favorite introuvable');
    }
    return row;
  }

  async update(
    userId: string,
    id: string,
    dto: UpdateFavoriteDestinationDto,
  ): Promise<FavoriteDestination> {
    const row = await this.repo.update(userId, id, dto);
    if (!row) {
      throw new NotFoundException('Destination favorite introuvable');
    }
    return row;
  }

  async remove(userId: string, id: string): Promise<void> {
    const ok = await this.repo.delete(userId, id);
    if (!ok) {
      throw new NotFoundException('Destination favorite introuvable');
    }
  }
}
