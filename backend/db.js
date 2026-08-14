const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

const poolConfig = {
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  multipleStatements: true // Needed to execute schema.sql which has multiple statements
};

let pool;

async function initializeDatabase() {
  try {
    // 1. Establish connection to MySQL server first (without database) to ensure it exists
    const connection = await mysql.createConnection(poolConfig);
    const dbName = process.env.DB_NAME || 'brain_builders_db';
    
    await connection.query(`CREATE DATABASE IF NOT EXISTS \`${dbName}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`);
    await connection.end();
    
    // 2. Create the connection pool targeting the database
    pool = mysql.createPool({
      ...poolConfig,
      database: dbName,
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0
    });
    
    console.log(`Connected to MySQL database: ${dbName}`);

    // 3. Auto-seed if the "users" table does not exist
    const [tables] = await pool.query(`SHOW TABLES LIKE 'users'`);
    if (tables.length === 0) {
      console.log('Database tables not found. Auto-executing schema.sql...');
      const schemaPath = path.join(__dirname, 'schema.sql');
      if (fs.existsSync(schemaPath)) {
        const sql = fs.readFileSync(schemaPath, 'utf8');
        await pool.query(sql);
        console.log('Database schema imported successfully.');
      } else {
        console.warn('schema.sql not found! Please import schema manually.');
      }
    }
  } catch (err) {
    console.error('Database connection / seeding failed:', err.message);
    // Note: Do not hard exit in case the service is stopped temporarily, let server try to start
  }
}

module.exports = {
  initializeDatabase,
  getPool: () => pool,
  query: async (sql, params) => {
    if (!pool) {
      throw new Error('Database pool not initialized yet.');
    }
    return pool.query(sql, params);
  }
};
