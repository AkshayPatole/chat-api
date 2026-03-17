const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const userModel = require('../models/userModel');
require('dotenv').config();

const signup = async (request, reply) => {
  try {
    const { username, email, password } = request.body;

    // Validate inputs
    if (!username || !email || !password) {
      return reply.code(400).send({ error: 'All fields (username, email, password) are required.' });
    }

    // Check if user already exists
    const existingUser = await userModel.getUserByEmail(email);
    if (existingUser) {
      return reply.code(400).send({ error: 'User with this email already exists.' });
    }

    // Hash the password securely
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // Save user to database
    const newUser = await userModel.createUser(username, email, hashedPassword);
    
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

const signin = async (request, reply) => {
  try {
    const { email, password } = request.body;

    // Validate inputs
    if (!email || !password) {
      return reply.code(400).send({ error: 'Email and password are required.' });
    }

    // Check if user exists in the database
    const user = await userModel.getUserByEmail(email);
    if (!user) {
      return reply.code(401).send({ error: 'Invalid email or password.' });
    }

    // Compare provided password with hashed password in database
    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return reply.code(401).send({ error: 'Invalid email or password.' });
    }

    // Generate JWT Token
    const token = jwt.sign(
      { id: user.id, email: user.email },
      process.env.JWT_SECRET || 'default_secret_key',
      { expiresIn: '1d' } // Token expires in 1 day
    );

    reply.code(200).send({
      message: 'Logged in successfully!',
      token: token,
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

module.exports = {
  signup,
  signin
};
