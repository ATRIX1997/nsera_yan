import { IsEnum } from 'class-validator';
import { TripPatchAction } from '../trip-patch-action.enum';

export class PatchTripDto {
  @IsEnum(TripPatchAction)
  action!: TripPatchAction;
}
