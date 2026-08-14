const http = require('http');

const BASE_URL = 'http://localhost:5001/api';

async function testEndpoint(endpoint) {
  const start = performance.now();
  try {
    const res = await fetch(`${BASE_URL}${endpoint}`);
    const data = await res.json();
    const end = performance.now();
    return {
      success: res.ok,
      status: res.status,
      durationMs: end - start,
      itemCount: Array.isArray(data) ? data.length : (data.counts ? 'stats' : typeof data)
    };
  } catch (err) {
    const end = performance.now();
    return {
      success: false,
      error: err.message,
      durationMs: end - start
    };
  }
}

async function runBenchmark() {
  console.log('=== Performance Benchmark for Brain Builders Backend ===');
  console.log(`Target URL: ${BASE_URL}\n`);

  const endpoints = [
    { name: 'Courses List', path: '/courses' },
    { name: 'Announcements List', path: '/announcements' },
    { name: 'Quizzes List (N+1 Query Potentially)', path: '/quizzes' },
    { name: 'Gallery List', path: '/gallery' }
  ];

  // 1. Warm up & Single request latency
  console.log('--- Single Request Latencies (Warm-up) ---');
  for (const ep of endpoints) {
    const result = await testEndpoint(ep.path);
    if (result.success) {
      console.log(`${ep.name.padEnd(40)}: ${result.durationMs.toFixed(2)}ms (Status: ${result.status}, Items: ${result.itemCount})`);
    } else {
      console.log(`${ep.name.padEnd(40)}: FAILED - ${result.error}`);
    }
  }
  console.log('');

  // 2. Load Testing (Serial execution - 20 runs)
  console.log('--- Average Latency Over 20 Serial Requests ---');
  for (const ep of endpoints) {
    let totalMs = 0;
    let minMs = Infinity;
    let maxMs = 0;
    let failures = 0;
    
    for (let i = 0; i < 20; i++) {
      const result = await testEndpoint(ep.path);
      if (result.success) {
        totalMs += result.durationMs;
        if (result.durationMs < minMs) minMs = result.durationMs;
        if (result.durationMs > maxMs) maxMs = result.durationMs;
      } else {
        failures++;
      }
    }
    
    const runs = 20 - failures;
    if (runs > 0) {
      const avgMs = totalMs / runs;
      console.log(`${ep.name.padEnd(40)}: Avg: ${avgMs.toFixed(2)}ms | Min: ${minMs.toFixed(2)}ms | Max: ${maxMs.toFixed(2)}ms (Failures: ${failures})`);
    } else {
      console.log(`${ep.name.padEnd(40)}: ALL REQUESTS FAILED`);
    }
  }
  console.log('');

  // 3. Concurrency test (5 parallel requests)
  console.log('--- Concurrency Test (5 Parallel Requests) ---');
  for (const ep of endpoints) {
    const start = performance.now();
    const promises = Array.from({ length: 5 }, () => testEndpoint(ep.path));
    const results = await Promise.all(promises);
    const end = performance.now();
    
    const durations = results.map(r => r.durationMs);
    const avgMs = durations.reduce((sum, d) => sum + d, 0) / durations.length;
    console.log(`${ep.name.padEnd(40)}: Total elapsed: ${(end - start).toFixed(2)}ms | Individual Avg: ${avgMs.toFixed(2)}ms`);
  }
  console.log('\n=========================================================');
}

runBenchmark();
