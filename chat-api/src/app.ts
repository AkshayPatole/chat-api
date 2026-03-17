import Fastify from 'fastify';
import 'dotenv/config';
import userRoutes from './routes/userRoutes';
import { sequelize } from './config/instance';

const app = Fastify({ logger: true });
const PORT = Number(process.env.PORT) || 3000;

app.get('/', async () => 'Welcome to Chat API Authentication Server with Fastify!');

app.register(userRoutes, { prefix: '/api/auth' });

const start = async (): Promise<void> => {
  try {
    await sequelize.authenticate();
    await sequelize.sync();
    await app.listen({ port: PORT, host: '0.0.0.0' });
    console.log(`Server is running on http://localhost:${PORT}`);
  } catch (err) {
    app.log.error(err);
    process.exit(1);
  }
};

start();
