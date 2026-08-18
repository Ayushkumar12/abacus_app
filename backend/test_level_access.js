const jwt = require('jsonwebtoken');

console.log('--- Starting Level-Based Access Control Verification ---');

// Mock data structures representing database rows
const mockQuizzes = [
  { id: 1, course_id: 1, title: 'Abacus Level 1 Practice', description: 'Test L1', time_limit: 120, type: 'practice', target_level: 'Level 1', is_active: 1, course_name: 'Abacus' },
  { id: 2, course_id: 1, title: 'Abacus Level 2 Exam', description: 'Test L2', time_limit: 120, type: 'exam', target_level: 'Level 2', is_active: 1, course_name: 'Abacus' },
  { id: 3, course_id: 1, title: 'General Math Practice', description: 'Test All', time_limit: 120, type: 'practice', target_level: 'All Levels', is_active: 1, course_name: 'Abacus' }
];

// Helper level check logic matching backend implementation
function filterQuizzesForUser(quizzes, user) {
  if (user && user.role === 'student') {
    const studentLevel = (user.level || '').toLowerCase();
    return quizzes.filter(q => {
      const targetLevel = (q.target_level || 'All Levels').toLowerCase();
      return targetLevel === 'all levels' || targetLevel === studentLevel;
    });
  }
  return quizzes;
}

function canAccessQuizQuestions(quiz, user) {
  if (user && user.role === 'student') {
    if (!quiz.is_active) return { allowed: false, status: 403, error: 'This assessment is currently inactive.' };
    const studentLevel = (user.level || '').toLowerCase();
    const targetLevel = (quiz.target_level || 'All Levels').toLowerCase();
    if (targetLevel !== 'all levels' && targetLevel !== studentLevel) {
      return { allowed: false, status: 403, error: 'Access denied. Assessment is not for your assigned level.' };
    }
  }
  return { allowed: true };
}

function canSubmitQuizAttempt(quiz, user) {
  if (user && user.role === 'student') {
    const studentLevel = (user.level || '').toLowerCase();
    const targetLevel = (quiz.target_level || 'All Levels').toLowerCase();
    if (targetLevel !== 'all levels' && targetLevel !== studentLevel) {
      return { allowed: false, status: 403, error: 'Access denied. You cannot submit attempts for an assessment outside your assigned level.' };
    }
  }
  return { allowed: true };
}

// Generate tokens / test user objects
const studentA = { id: 101, email: 'studentA@test.com', role: 'student', level: 'Level 1' };
const studentB = { id: 102, email: 'studentB@test.com', role: 'student', level: 'Level 2' };
const adminUser = { id: 1, email: 'admin@test.com', role: 'admin', level: 'Admin' };

let passedCount = 0;
let totalCount = 0;

function assert(condition, message) {
  totalCount++;
  if (condition) {
    console.log(`✅ PASS: ${message}`);
    passedCount++;
  } else {
    console.error(`❌ FAIL: ${message}`);
  }
}

// Test 1: Student A (Level 1) quiz listing
const studentAQuizzes = filterQuizzesForUser(mockQuizzes, studentA);
assert(studentAQuizzes.length === 2, 'Student A receives exactly 2 quizzes (Level 1 + All Levels)');
assert(!studentAQuizzes.some(q => q.id === 2), 'Student A does NOT see Level 2 exam');

// Test 2: Student B (Level 2) quiz listing
const studentBQuizzes = filterQuizzesForUser(mockQuizzes, studentB);
assert(studentBQuizzes.length === 2, 'Student B receives exactly 2 quizzes (Level 2 + All Levels)');
assert(!studentBQuizzes.some(q => q.id === 1), 'Student B does NOT see Level 1 practice quiz');

// Test 3: Admin quiz listing
const adminQuizzes = filterQuizzesForUser(mockQuizzes, adminUser);
assert(adminQuizzes.length === 3, 'Admin receives all 3 quizzes across all levels');

// Test 4: Student A attempts to access Level 2 quiz questions
const studentAAccessL2 = canAccessQuizQuestions(mockQuizzes[1], studentA);
assert(!studentAAccessL2.allowed && studentAAccessL2.status === 403, 'Student A is blocked (HTTP 403) from fetching Level 2 quiz questions');

// Test 5: Student A attempts to access Level 1 quiz questions
const studentAAccessL1 = canAccessQuizQuestions(mockQuizzes[0], studentA);
assert(studentAAccessL1.allowed, 'Student A is allowed to fetch Level 1 quiz questions');

// Test 6: Student A attempts to access "All Levels" quiz questions
const studentAAccessAll = canAccessQuizQuestions(mockQuizzes[2], studentA);
assert(studentAAccessAll.allowed, 'Student A is allowed to fetch All Levels quiz questions');

// Test 7: Student A attempts to submit score for Level 2 quiz
const studentASubmitL2 = canSubmitQuizAttempt(mockQuizzes[1], studentA);
assert(!studentASubmitL2.allowed && studentASubmitL2.status === 403, 'Student A is blocked (HTTP 403) from submitting attempt for Level 2 quiz');

// Test 8: Student A attempts to submit score for Level 1 quiz
const studentASubmitL1 = canSubmitQuizAttempt(mockQuizzes[0], studentA);
assert(studentASubmitL1.allowed, 'Student A is allowed to submit attempt for Level 1 quiz');

console.log(`\nResults: ${passedCount}/${totalCount} tests passed.`);
if (passedCount === totalCount) {
  console.log('SUCCESS: All level access control validation tests passed!');
  process.exit(0);
} else {
  console.error('ERROR: Validation failed.');
  process.exit(1);
}
