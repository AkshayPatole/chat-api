import { FastifyInstance } from 'fastify';
import * as userController from '../controllers/userController';

const userRoutes = async (fastify: FastifyInstance): Promise<void> => {
  fastify.post('/signup', userController.signup);
  fastify.post('/signin', userController.signin);
};

export default userRoutes;
