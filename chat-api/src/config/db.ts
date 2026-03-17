import mysql, { Pool, ResultSetHeader, RowDataPacket } from 'mysql2/promise';
import 'dotenv/config';

const pool: Pool = mysql.createPool({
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

export const db = {
  query: async <T extends RowDataPacket[] = RowDataPacket[]>(
    text: string,
    params: unknown[] = []
  ): Promise<T> => {
    const [rows] = await pool.query<T>(text, params);
    return rows;
  },
  execute: async (
    text: string,
    params: any[] = []
  ): Promise<ResultSetHeader> => {
    const [result] = await pool.execute<ResultSetHeader>(text, params);
    return result;
  }
};
