const db = require('../config/db');

// Database table initialization
const createUserTable = async () => {
  const queryText = `
    CREATE TABLE IF NOT EXISTS users (
      id INT AUTO_INCREMENT PRIMARY KEY,
      username VARCHAR(100) NOT NULL,
      email VARCHAR(100) UNIQUE NOT NULL,
      password VARCHAR(255) NOT NULL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );
  `;
  try {
    await db.query(queryText);
    console.log('Users table initialized successfully.');
  } catch (error) {
    console.error('Error creating users table:', error);
  }
};

const createUser = async (username, email, hashedPassword) => {
  const query = 'INSERT INTO users (username, email, password) VALUES (?, ?, ?)';
  const values = [username, email, hashedPassword];
  const { rows } = await db.query(query, values);
  
  // In MySQL, to get the inserted row without returning, we either fetch it or construct it.
  // The 'rows' from an INSERT in mysql2 is an OkPacket containing insertId.
  return {
    id: rows.insertId,
    username,
    email,
    created_at: new Date()
  };
};

const getUserByEmail = async (email) => {
  const query = 'SELECT * FROM users WHERE email = ?';
  const { rows } = await db.query(query, [email]);
  return rows[0]; // Returns undefined if user is not found
};

module.exports = {
  createUserTable,
  createUser,
  getUserByEmail
};
