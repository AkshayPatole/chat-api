const userController = require('../controllers/userController');

async function userRoutes(fastify, options) {
  fastify.post('/signup', userController.signup);
  fastify.post('/signin', userController.signin);
}

module.exports = userRoutes;
