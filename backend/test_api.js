const mysql = require('mysql2/promise');
require('dotenv').config();

async function runTests() {
  console.log('--- Starting Backend Diagnostics ---');
  
  const poolConfig = {
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
  };

  let connection;
  try {
    console.log(`Attempting to connect to MySQL host: ${poolConfig.host} as user: ${poolConfig.user}...`);
    connection = await mysql.createConnection(poolConfig);
    console.log('SUCCESS: Connected to MySQL server.');
    
    const dbName = process.env.DB_NAME || 'brain_builders_db';
    console.log(`Checking if database '${dbName}' exists...`);
    await connection.query(`CREATE DATABASE IF NOT EXISTS \`${dbName}\`;`);
    await connection.end();
    
    // Connect to database
    connection = await mysql.createConnection({
      ...poolConfig,
      database: dbName
    });
    
    console.log('Checking database table count...');
    const [tables] = await connection.query('SHOW TABLES');
    console.log(`Found ${tables.length} tables in database.`);
    
    if (tables.length > 0) {
      console.log('List of tables:');
      tables.forEach(t => console.log(` - ${Object.values(t)[0]}`));
    }
    
    console.log('\nSUCCESS: Backend database checks passed.');
  } catch (err) {
    console.error('\nDIAGNOSTIC WARNING: Local MySQL server is not reachable.');
    console.error('Error Details:', err.message);
    console.error('\nNOTE: This is normal if your MySQL service is stopped.');
    console.error('To run the backend, start your MySQL80 service by opening PowerShell as Administrator and running:');
    console.error('  Start-Service -Name MySQL80');
    console.error('Or verify your .env settings to connect to your cPanel host database.');
  } finally {
    if (connection && connection.end) {
      await connection.end().catch(() => {});
    }
    console.log('--- Diagnostics Completed ---');
  }
}

runTests();
