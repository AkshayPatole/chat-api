"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.signin = exports.signup = void 0;
const bcrypt_1 = __importDefault(require("bcrypt"));
const jsonwebtoken_1 = __importDefault(require("jsonwebtoken"));
const userModel_1 = __importDefault(require("../models/userModel"));
const signup = async (request, reply) => {
    try {
        const { username, email, password } = request.body;
        if (!username || !email || !password) {
            reply.code(400).send({ error: 'All fields (username, email, password) are required.' });
            return;
        }
        const existingUser = await userModel_1.default.findOne({ where: { email } });
        if (existingUser) {
            reply.code(400).send({ error: 'User with this email already exists.' });
            return;
        }
        const salt = await bcrypt_1.default.genSalt(10);
        const hashedPassword = await bcrypt_1.default.hash(password, salt);
        const newUser = await userModel_1.default.create({ username, email, password: hashedPassword });
        reply.code(201).send({
            message: 'User registered successfully!',
            user: {
                id: newUser.id,
                username: newUser.username,
                email: newUser.email
            }
        });
    }
    catch (error) {
        console.error('Signup Error:', error);
        reply.code(500).send({ error: 'Internal server error during completely signing up.' });
    }
};
exports.signup = signup;
const signin = async (request, reply) => {
    try {
        const { email, password } = request.body;
        if (!email || !password) {
            reply.code(400).send({ error: 'Email and password are required.' });
            return;
        }
        const user = await userModel_1.default.findOne({ where: { email } });
        if (!user) {
            reply.code(401).send({ error: 'Invalid email or password.' });
            return;
        }
        const isPasswordValid = await bcrypt_1.default.compare(password, user.password);
        if (!isPasswordValid) {
            reply.code(401).send({ error: 'Invalid email or password.' });
            return;
        }
        const token = jsonwebtoken_1.default.sign({ id: user.id, email: user.email }, process.env.JWT_SECRET || 'default_secret_key', { expiresIn: '1d' });
        reply.code(200).send({
            message: 'Logged in successfully!',
            token,
            user: {
                id: user.id,
                username: user.username,
                email: user.email
            }
        });
    }
    catch (error) {
        console.error('Signin Error:', error);
        reply.code(500).send({ error: 'Internal server error during signin.' });
    }
};
exports.signin = signin;
