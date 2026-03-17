"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const fastify_1 = __importDefault(require("fastify"));
require("dotenv/config");
const userRoutes_1 = __importDefault(require("./routes/userRoutes"));
const instance_1 = require("./config/instance");
const app = (0, fastify_1.default)({ logger: true });
const PORT = Number(process.env.PORT) || 3000;
app.get('/', async () => 'Welcome to Chat API Authentication Server with Fastify!');
app.register(userRoutes_1.default, { prefix: '/api/auth' });
const start = async () => {
    try {
        await instance_1.sequelize.authenticate();
        await instance_1.sequelize.sync();
        await app.listen({ port: PORT, host: '0.0.0.0' });
        console.log(`Server is running on http://localhost:${PORT}`);
    }
    catch (err) {
        app.log.error(err);
        process.exit(1);
    }
};
start();
