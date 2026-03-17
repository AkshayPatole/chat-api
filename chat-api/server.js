const fastify = require('fastify')({ logger: true });
require('dotenv').config();
const userRoutes = require('./routes/userRoutes');
const { createUserTable } = require('./models/userModel');

const PORT = process.env.PORT || 3000;

// Initialize MySQL tables automatically when server starts
createUserTable();

// Base route for testing
fastify.get('/', async (request, reply) => {
  return 'Welcome to Chat API Authentication Server with Fastify!';
});

// Register API Routes
fastify.register(userRoutes, { prefix: '/api/auth' });

// Start the server
const start = async () => {
  try {
    await fastify.listen({ port: PORT, host: '0.0.0.0' });
    console.log(`Server is running on http://localhost:${PORT}`);
  } catch (err) {
    fastify.log.error(err);
    process.exit(1);
  }
};
start();