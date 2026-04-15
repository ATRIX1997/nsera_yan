import { IsEnum, IsOptional, IsString, MinLength } from 'class-validator';

export enum FcmPlatformDto {
  android = 'android',
  ios = 'ios',
  web = 'web',
}

export class RegisterFcmTokenDto {
  @IsString()
  @MinLength(10)
  token!: string;

  @IsOptional()
  @IsEnum(FcmPlatformDto)
  platform?: FcmPlatformDto;
}
