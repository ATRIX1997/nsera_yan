import { IsEnum, IsOptional, IsString, Matches, MaxLength, MinLength } from 'class-validator';
import { TrustedContactChannel } from '../../mvp/domain/trusted-contact-channel.enum';

const E164_REGEX = /^\+[1-9]\d{1,14}$/;

export class UpdateTrustedContactDto {
  @IsOptional()
  @IsString()
  @MinLength(1)
  @MaxLength(200)
  name?: string;

  @IsOptional()
  @IsString()
  @Matches(E164_REGEX, { message: 'phoneE164 doit être au format E.164 (+…)' })
  phoneE164?: string;

  @IsOptional()
  @IsEnum(TrustedContactChannel)
  channel?: TrustedContactChannel;
}
