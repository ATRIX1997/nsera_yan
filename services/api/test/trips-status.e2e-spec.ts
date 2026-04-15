import { INestApplication } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types';
import { AppModule } from '../src/app.module';
import { TripStatus } from '../src/mvp/domain/trip-status.enum';
import { TrustedContactChannel } from '../src/mvp/domain/trusted-contact-channel.enum';
import { SUPABASE_ADMIN_CLIENT } from '../src/supabase/supabase.constants';
import { applyValidationGlobals } from './apply-globals';
import { createE2eMockSupabaseAdminClient } from './e2e-mock-supabase.client';
import { signTestAccessToken } from './sign-test-jwt';

interface ResourceWithId {
  id: string;
}

interface TripResponseBody extends ResourceWithId {
  status: TripStatus;
  safetyMarginMinutes?: number;
}

interface TrustedContactResponseBody extends ResourceWithId {
  channel: TrustedContactChannel;
  phoneE164?: string;
}

describe('Trips — cycle de vie REST (e2e)', () => {
  let app: INestApplication<App>;
  let token: string;

  beforeEach(async () => {
    token = await signTestAccessToken(
      process.env.SUPABASE_JWT_SECRET!,
      '33333333-3333-3333-3333-333333333333',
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

  async function createDestination(): Promise<string> {
    const destRes = await request(app.getHttpServer())
      .post('/favorite-destinations')
      .set('Authorization', `Bearer ${token}`)
      .send({ name: 'Lieu', lat: 48.8566, lng: 2.3522 })
      .expect(201);
    return (destRes.body as ResourceWithId).id;
  }

  it('enchaîne active -> alert_pending -> alert_sent -> completed (POST complete)', async () => {
    const destinationId = await createDestination();

    const tripRes = await request(app.getHttpServer())
      .post('/trips')
      .set('Authorization', `Bearer ${token}`)
      .send({ destinationId, safetyMarginMinutes: 15 })
      .expect(201);
    const tripBody = tripRes.body as TripResponseBody;
    expect(tripBody.status).toBe(TripStatus.ACTIVE);
    const tripId = tripBody.id;

    await request(app.getHttpServer())
      .patch(`/trips/${tripId}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ action: 'enter_alert_pending' })
      .expect(200);

    await request(app.getHttpServer())
      .patch(`/trips/${tripId}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ action: 'enter_alert_sent' })
      .expect(200);

    const closed = await request(app.getHttpServer())
      .post(`/trips/${tripId}/complete`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect((closed.body as TripResponseBody).status).toBe(TripStatus.COMPLETED);
  });

  it('rejette enter_alert_sent depuis active (400)', async () => {
    const destinationId = await createDestination();
    const tripRes = await request(app.getHttpServer())
      .post('/trips')
      .set('Authorization', `Bearer ${token}`)
      .send({ destinationId, safetyMarginMinutes: 10 })
      .expect(201);
    const tripId = (tripRes.body as ResourceWithId).id;

    await request(app.getHttpServer())
      .patch(`/trips/${tripId}`)
      .set('Authorization', `Bearer ${token}`)
      .send({ action: 'enter_alert_sent' })
      .expect(400);
  });

  it('409 si un second POST /trips alors qu’un trajet est encore en cours', async () => {
    const destinationId = await createDestination();
    await request(app.getHttpServer())
      .post('/trips')
      .set('Authorization', `Bearer ${token}`)
      .send({ destinationId, safetyMarginMinutes: 10 })
      .expect(201);

    await request(app.getHttpServer())
      .post('/trips')
      .set('Authorization', `Bearer ${token}`)
      .send({ destinationId, safetyMarginMinutes: 12 })
      .expect(409);
  });

  it('GET /trips/active renvoie le trajet en cours puis null après complete', async () => {
    const destinationId = await createDestination();
    const tripRes = await request(app.getHttpServer())
      .post('/trips')
      .set('Authorization', `Bearer ${token}`)
      .send({ destinationId, safetyMarginMinutes: 5 })
      .expect(201);
    const tripId = (tripRes.body as ResourceWithId).id;

    const active1 = await request(app.getHttpServer())
      .get('/trips/active')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect((active1.body as { trip: TripResponseBody | null }).trip?.id).toBe(tripId);

    await request(app.getHttpServer())
      .post(`/trips/${tripId}/complete`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    const active2 = await request(app.getHttpServer())
      .get('/trips/active')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect((active2.body as { trip: TripResponseBody | null }).trip).toBeNull();
  });

  it('GET /trips pagine l’historique (total, limit)', async () => {
    const destinationId = await createDestination();
    const t1 = await request(app.getHttpServer())
      .post('/trips')
      .set('Authorization', `Bearer ${token}`)
      .send({ destinationId, safetyMarginMinutes: 10 })
      .expect(201);
    await request(app.getHttpServer())
      .post(`/trips/${(t1.body as ResourceWithId).id}/complete`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    await request(app.getHttpServer())
      .post('/trips')
      .set('Authorization', `Bearer ${token}`)
      .send({ destinationId, safetyMarginMinutes: 11 })
      .expect(201);

    const page = await request(app.getHttpServer())
      .get('/trips')
      .query({ limit: 1, offset: 0 })
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    const body = page.body as { items: TripResponseBody[]; total: number; limit: number };
    expect(body.total).toBe(2);
    expect(body.items).toHaveLength(1);
    expect(body.limit).toBe(1);
  });

  it('CRUD contact de confiance avec canal enum', async () => {
    const res = await request(app.getHttpServer())
      .post('/trusted-contacts')
      .set('Authorization', `Bearer ${token}`)
      .send({
        name: 'Proche',
        phoneE164: '+33612345678',
        channel: TrustedContactChannel.WHATSAPP,
      })
      .expect(201);
    const body = res.body as TrustedContactResponseBody;
    expect(body.channel).toBe(TrustedContactChannel.WHATSAPP);
    expect(body.phoneE164).toBe('+33612345678');
    await request(app.getHttpServer())
      .get(`/trusted-contacts/${body.id}`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
  });
});
