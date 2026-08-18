module.exports = {
  apps: [
    {
      name: 'app2.brainbuilderchess.com',
      script: 'server.js',
      cwd: __dirname,
      exec_mode: 'fork',
      instances: 1,
      autorestart: true,
      watch: false,
      max_memory_restart: '500M',
      restart_delay: 3000,
      exp_backoff_restart_delay: 2000,
      min_uptime: '10s',
      max_restarts: 15,
      node_args: '--max-old-space-size=384',
      env: {
        NODE_ENV: 'production',
        PORT: 5001
      }
    }
  ]
};
