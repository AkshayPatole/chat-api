import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import { FastifyReply, FastifyRequest } from 'fastify';
import { SigninBody, SignupBody } from '../interfaces/user';
import UserModel from '../models/userModel';

export const signup = async (
  request: FastifyRequest<{ Body: SignupBody }>,
  reply: FastifyReply
): Promise<void> => {
  try {
    const { username, email, password } = request.body;

    if (!username || !email || !password) {
      reply.code(400).send({ error: 'All fields (username, email, password) are required.' });
      return;
    }

    const existingUser = await UserModel.findOne({ where: { email } });
    if (existingUser) {
      reply.code(400).send({ error: 'User with this email already exists.' });
      return;
    }

    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    const newUser = await UserModel.create({ username, email, password: hashedPassword });

    reply.code(201).send({
      message: 'User registered successfully!',
      user: {
        id: newUser.id,
        username: newUser.username,
        email: newUser.email
      }
    });
  } catch (error) {
    console.error('Signup Error:', error);
    reply.code(500).send({ error: 'Internal server error during completely signing up.' });
  }
};

export const signin = async (
  request: FastifyRequest<{ Body: SigninBody }>,
  reply: FastifyReply
): Promise<void> => {
  try {
    const { email, password } = request.body;

    if (!email || !password) {
      reply.code(400).send({ error: 'Email and password are required.' });
      return;
    }

    const user = await UserModel.findOne({ where: { email } });
    if (!user) {
      reply.code(401).send({ error: 'Invalid email or password.' });
      return;
    }

    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      reply.code(401).send({ error: 'Invalid email or password.' });
      return;
    }

    const token = jwt.sign(
      { id: user.id, email: user.email },
      process.env.JWT_SECRET || 'default_secret_key',
      { expiresIn: '1d' }
    );

    reply.code(200).send({
      message: 'Logged in successfully!',
      token,
      user: {
        id: user.id,
        username: user.username,
        email: user.email
      }
    });
  } catch (error) {
    console.error('Signin Error:', error);
    reply.code(500).send({ error: 'Internal server error during signin.' });
  }
};
