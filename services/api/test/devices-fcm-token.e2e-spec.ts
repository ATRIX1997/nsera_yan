import { INestApplication } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types';
import { AppModule } from '../src/app.module';
import { SUPABASE_ADMIN_CLIENT } from '../src/supabase/supabase.constants';
import { applyValidationGlobals } from './apply-globals';
import { createE2eMockSupabaseAdminClient } from './e2e-mock-supabase.client';
import { signTestAccessToken } from './sign-test-jwt';

/** Token factice ≥ 32 caractères (validation DTO). */
const DUMMY_FCM =
  'e2e_dummy_fcm_token______________________________________________';

describe('Devices — FCM token (e2e)', () => {
  let app: INestApplication<App>;
  let token: string;

  beforeEach(async () => {
    token = await signTestAccessToken(
      process.env.SUPABASE_JWT_SECRET!,
      '44444444-4444-4444-4444-444444444444',
    );
    const mockClient = createE2eMockSupabaseAdminClient();
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(SUPABASE_ADMIN_CLIENT)
      .useValue(mockClient)
      .compile();

    app = moduleFixture.createNestApplication();
    applyValidationGlobals(app);
    await app.init();
  });

  afterEach(async () => {
    await app.close();
  });

  it('POST /devices/fcm-token accepte un token et renvoie ok', async () => {
    const res = await request(app.getHttpServer())
      .post('/devices/fcm-token')
      .set('Authorization', `Bearer ${token}`)
      .send({ token: DUMMY_FCM })
      .expect(201);

    expect(res.body).toMatchObject({ ok: true });
    expect(typeof res.body.updatedAt).toBe('string');
  });

  it('rejette un token trop court', async () => {
    await request(app.getHttpServer())
      .post('/devices/fcm-token')
      .set('Authorization', `Bearer ${token}`)
      .send({ token: 'short' })
      .expect(400);
  });
});
