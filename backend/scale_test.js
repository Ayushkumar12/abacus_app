const db = require('./db');

async function scaleUp() {
  console.log('--- Initializing database for scale test ---');
  await db.initializeDatabase();
  const pool = db.getPool();

  console.log('Inserting 50 dummy quizzes and their questions...');
  
  // Get course_id 1 (Abacus)
  const courseId = 1;

  for (let i = 1; i <= 50; i++) {
    const quizTitle = `Scalability Test Quiz ${i}`;
    const quizDesc = `This is quiz number ${i} for scale testing.`;
    
    const [quizResult] = await db.query(
      'INSERT INTO quizzes (course_id, title, description) VALUES (?, ?, ?)',
      [courseId, quizTitle, quizDesc]
    );
    const quizId = quizResult.insertId;

    // Add a few dummy questions for each quiz
    const questionText = `What is 2 + 2 for quiz ${i}?`;
    await db.query(
      'INSERT INTO questions (quiz_id, question_text, option_a, option_b, option_c, option_d, correct_option) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [quizId, questionText, '3', '4', '5', '6', 'B']
    );
  }

  console.log('Successfully inserted 50 quizzes and 50 questions.');
  process.exit(0);
}

scaleUp().catch(err => {
  console.error(err);
  process.exit(1);
});
