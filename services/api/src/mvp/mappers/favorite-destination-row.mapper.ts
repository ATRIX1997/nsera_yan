import { FavoriteDestination } from '../domain/favorite-destination.entity';

export type DestinationViewRow = {
  id: string;
  user_id: string;
  name: string;
  address_text: string | null;
  lng: number;
  lat: number;
  created_at: string;
};

export function mapFavoriteDestinationViewRow(r: DestinationViewRow): FavoriteDestination {
  const createdAt = r.created_at;
  return {
    id: r.id,
    userId: r.user_id,
    name: r.name,
    lat: r.lat,
    lng: r.lng,
    addressText: r.address_text ?? undefined,
    createdAt,
    updatedAt: createdAt,
  };
}
