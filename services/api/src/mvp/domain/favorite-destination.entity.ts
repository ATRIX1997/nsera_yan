export interface FavoriteDestination {
  id: string;
  userId: string;
  name: string;
  lat: number;
  lng: number;
  addressText?: string;
  /** La table SQL n’a pas `updated_at` ; on duplique `createdAt` pour stabilité JSON. */
  createdAt: string;
  updatedAt: string;
}
