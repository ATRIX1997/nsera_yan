import { Module } from '@nestjs/common';
import { AuthModule } from '../auth/auth.module';
import { FavoriteDestinationsController } from './favorite-destinations.controller';
import { FavoriteDestinationsService } from './favorite-destinations.service';

@Module({
  imports: [AuthModule],
  controllers: [FavoriteDestinationsController],
  providers: [FavoriteDestinationsService],
})
export class FavoriteDestinationsModule {}
