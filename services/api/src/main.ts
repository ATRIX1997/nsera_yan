import { ConfigService } from '@nestjs/config';
import { createNestApplication } from './bootstrap/create-app';

async function bootstrap() {
  const app = await createNestApplication();
  const config = app.get(ConfigService);
  const port = config.get<number>('PORT', 3000);
  await app.listen(port);
}
void bootstrap();
