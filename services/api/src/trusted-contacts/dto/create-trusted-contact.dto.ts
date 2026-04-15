import { IsEnum, IsString, Matches, MaxLength, MinLength } from 'class-validator';
import { TrustedContactChannel } from '../../mvp/domain/trusted-contact-channel.enum';

/** E.164 simplifié (ex. +33612345678). */
const E164_REGEX = /^\+[1-9]\d{1,14}$/;

export class CreateTrustedContactDto {
  @IsString()
  @MinLength(1)
  @MaxLength(200)
  name!: string;

  @IsString()
  @Matches(E164_REGEX, { message: 'phoneE164 doit être au format E.164 (+…)' })
  phoneE164!: string;

  @IsEnum(TrustedContactChannel)
  channel!: TrustedContactChannel;
}
