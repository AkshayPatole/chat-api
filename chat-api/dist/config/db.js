"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.db = void 0;
const promise_1 = __importDefault(require("mysql2/promise"));
require("dotenv/config");
const pool = promise_1.default.createPool({
    user: process.env.DB_USER,
    host: process.env.DB_HOST,
    database: process.env.DB_NAME,
    password: process.env.DB_PASSWORD,
    port: Number(process.env.DB_PORT) || 3306,
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0
});
pool.getConnection()
    .then((connection) => {
    console.log('Connected to the MySQL database.');
    connection.release();
})
    .catch((err) => {
    console.error('Unexpected error on idle MySQL client', err);
});
exports.db = {
    query: async (text, params = []) => {
        const [rows] = await pool.query(text, params);
        return rows;
    },
    execute: async (text, params = []) => {
        const [result] = await pool.execute(text, params);
        return result;
    }
};
