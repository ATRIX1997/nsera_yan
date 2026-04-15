import { FavoriteDestination } from '../domain/favorite-destination.entity';

export interface CreateFavoriteDestinationInput {
  name: string;
  lat: number;
  lng: number;
  addressText?: string;
}

export interface UpdateFavoriteDestinationInput {
  name?: string;
  lat?: number;
  lng?: number;
  addressText?: string;
}

export interface FavoriteDestinationsRepository {
  create(userId: string, input: CreateFavoriteDestinationInput): Promise<FavoriteDestination>;
  findAllByUser(userId: string): Promise<FavoriteDestination[]>;
  findById(userId: string, id: string): Promise<FavoriteDestination | null>;
  update(
    userId: string,
    id: string,
    input: UpdateFavoriteDestinationInput,
  ): Promise<FavoriteDestination | null>;
  delete(userId: string, id: string): Promise<boolean>;
}
