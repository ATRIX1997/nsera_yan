import { ConfigService } from '@nestjs/config';
import { FcmSenderService } from './fcm-sender.service';

describe('FcmSenderService', () => {
  it('sendSafetyCheckIn résout sans erreur en mode stub (pas de credentials)', async () => {
    const config = {
      get: jest.fn().mockReturnValue(''),
    } as unknown as ConfigService;
    const svc = new FcmSenderService(config);
    svc.onModuleInit();
    await expect(svc.sendSafetyCheckIn(['a', 'b'], 'trip-1')).resolves.toBeUndefined();
  });

  it('sendSafetyCheckIn ne fait rien si la liste de tokens est vide', async () => {
    const config = {
      get: jest.fn().mockReturnValue(''),
    } as unknown as ConfigService;
    const svc = new FcmSenderService(config);
    svc.onModuleInit();
    await expect(svc.sendSafetyCheckIn([], 'trip-2')).resolves.toBeUndefined();
  });
});
