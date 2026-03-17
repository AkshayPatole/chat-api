const mysql = require('mysql2/promise');
require('dotenv').config();

const pool = mysql.createPool({
  user: process.env.DB_USER,
  host: process.env.DB_HOST,
  database: process.env.DB_NAME,
  password: process.env.DB_PASSWORD,
  port: process.env.DB_PORT || 3306,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0
});

pool.getConnection()
  .then(connection => {
    console.log('Connected to the MySQL database.');
    connection.release();
  })
  .catch(err => {
    console.error('Unexpected error on idle MySQL client', err);
  });

module.exports = {
  // Wrap to emulate pg's return signature: { rows: [...] }
  query: async (text, params) => {
    const [rows, fields] = await pool.query(text, params);
    return { rows };
  },
};
