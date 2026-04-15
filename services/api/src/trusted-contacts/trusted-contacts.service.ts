import { Inject, Injectable, NotFoundException } from '@nestjs/common';
import { TrustedContact } from '../mvp/domain/trusted-contact.entity';
import { TRUSTED_CONTACTS_REPOSITORY } from '../mvp/repositories/repository.tokens';
import type { TrustedContactsRepository } from '../mvp/repositories/trusted-contacts.repository';
import { CreateTrustedContactDto } from './dto/create-trusted-contact.dto';
import { UpdateTrustedContactDto } from './dto/update-trusted-contact.dto';

@Injectable()
export class TrustedContactsService {
  constructor(
    @Inject(TRUSTED_CONTACTS_REPOSITORY)
    private readonly repo: TrustedContactsRepository,
  ) {}

  create(userId: string, dto: CreateTrustedContactDto): Promise<TrustedContact> {
    return this.repo.create(userId, {
      name: dto.name,
      phoneE164: dto.phoneE164,
      channel: dto.channel,
    });
  }

  async findAll(userId: string): Promise<TrustedContact[]> {
    return this.repo.findAllByUser(userId);
  }

  async findOne(userId: string, id: string): Promise<TrustedContact> {
    const row = await this.repo.findById(userId, id);
    if (!row) {
      throw new NotFoundException('Contact de confiance introuvable');
    }
    return row;
  }

  async update(userId: string, id: string, dto: UpdateTrustedContactDto): Promise<TrustedContact> {
    const row = await this.repo.update(userId, id, {
      name: dto.name,
      phoneE164: dto.phoneE164,
      channel: dto.channel,
    });
    if (!row) {
      throw new NotFoundException('Contact de confiance introuvable');
    }
    return row;
  }

  async remove(userId: string, id: string): Promise<void> {
    const ok = await this.repo.delete(userId, id);
    if (!ok) {
      throw new NotFoundException('Contact de confiance introuvable');
    }
  }
}
