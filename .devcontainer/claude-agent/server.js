#!/usr/bin/env node

const express = require('express');
const cors = require('cors');
const { exec, spawn } = require('child_process');
const { promisify } = require('util');
const fs = require('fs').promises;
const path = require('path');
const winston = require('winston');
const WebSocket = require('ws');

const execAsync = promisify(exec);

// Ensure logs directory exists
const logsDir = '/workspace/logs';
if (!require('fs').existsSync(logsDir)) {
  require('fs').mkdirSync(logsDir, { recursive: true });
}

// Configure logging
const logger = winston.createLogger({
  level: 'info',
  format: winston.format.combine(
    winston.format.timestamp(),
    winston.format.json()
  ),
  transports: [
    new winston.transports.File({ filename: '/workspace/logs/claude-agent.log' }),
    new winston.transports.Console({
      format: winston.format.simple()
    })
  ]
});

const app = express();
app.use(cors());
app.use(express.json({ limit: '10mb' }));

// State management
const state = {
  builds: [],
  tests: [],
  checkpoints: [],
  activeProcesses: new Map()
};

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({
    status: 'healthy',
    uptime: process.uptime(),
    memory: process.memoryUsage(),
    activeProcesses: state.activeProcesses.size
  });
});

// Status endpoint
app.get('/status', async (req, res) => {
  try {
    const terraformBuilt = await fs.access('/workspace/.artifacts/bin/terraform')
      .then(() => true)
      .catch(() => false);
    
    const goVersion = await execAsync('go version')
      .then(r => r.stdout.trim())
      .catch(() => 'Not available');
    
    res.json({
      workspace: '/workspace',
      terraform: '/workspace/terraform',
      terraformBuilt,
      tools: {
        go: goVersion,
        terraform: terraformBuilt ? '/workspace/.artifacts/bin/terraform' : null,
        delve: await checkCommand('dlv version')
      },
      stats: {
        builds: state.builds.length,
        tests: state.tests.length,
        checkpoints: state.checkpoints.length
      }
    });
  } catch (error) {
    logger.error('Status check failed:', error);
    res.status(500).json({ error: error.message });
  }
});

// Execute command endpoint
app.post('/execute', async (req, res) => {
  const { command, cwd = '/workspace', env = {}, timeout = 120000 } = req.body;
  const processId = Date.now().toString();
  
  logger.info(`Executing command: ${command} in ${cwd}`);
  
  try {
    const child = spawn('bash', ['-c', command], {
      cwd,
      env: { ...process.env, ...env },
      shell: false
    });
    
    state.activeProcesses.set(processId, child);
    
    let stdout = '';
    let stderr = '';
    let timedOut = false;
    
    const timer = setTimeout(() => {
      timedOut = true;
      child.kill('SIGTERM');
    }, timeout);
    
    child.stdout.on('data', (data) => {
      stdout += data.toString();
    });
    
    child.stderr.on('data', (data) => {
      stderr += data.toString();
    });
    
    await new Promise((resolve, reject) => {
      child.on('close', (code) => {
        clearTimeout(timer);
        state.activeProcesses.delete(processId);
        
        if (timedOut) {
          reject(new Error(`Command timed out after ${timeout}ms`));
        } else {
          resolve(code);
        }
      });
      
      child.on('error', (err) => {
        clearTimeout(timer);
        state.activeProcesses.delete(processId);
        reject(err);
      });
    }).then((code) => {
      res.json({
        success: code === 0,
        code,
        stdout,
        stderr,
        processId
      });
    }).catch((error) => {
      res.status(500).json({
        success: false,
        error: error.message,
        stdout,
        stderr,
        processId
      });
    });
    
  } catch (error) {
    logger.error('Command execution failed:', error);
    state.activeProcesses.delete(processId);
    res.status(500).json({ 
      success: false,
      error: error.message,
      processId 
    });
  }
});

// Terraform-specific endpoints
app.post('/terraform/build', async (req, res) => {
  const { clean = false } = req.body;
  
  try {
    logger.info('Building Terraform...');
    
    if (clean) {
      await execAsync('rm -rf /workspace/.artifacts/bin/terraform', {
        cwd: '/workspace/terraform'
      });
    }
    
    const result = await execAsync('go build -o /workspace/.artifacts/bin/terraform .', {
      cwd: '/workspace/terraform',
      timeout: 300000
    });
    
    state.builds.push({
      timestamp: new Date().toISOString(),
      success: true,
      clean
    });
    
    res.json({
      success: true,
      output: result.stdout,
      error: result.stderr,
      path: '/workspace/.artifacts/bin/terraform'
    });
    
  } catch (error) {
    state.builds.push({
      timestamp: new Date().toISOString(),
      success: false,
      error: error.message
    });
    
    logger.error('Build failed:', error);
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});

app.post('/terraform/test', async (req, res) => {
  const { pattern, quick = false, race = false, timeout = 600000 } = req.body;
  
  try {
    logger.info(`Running tests: pattern=${pattern}, quick=${quick}, race=${race}`);
    
    let command = 'go test';
    if (race) command += ' -race';
    if (pattern) command += ` -run ${pattern}`;
    if (quick) command += ' -short';
    command += ' ./...';
    
    const result = await execAsync(command, {
      cwd: '/workspace/terraform',
      timeout,
      maxBuffer: 10 * 1024 * 1024 // 10MB buffer
    });
    
    const success = !result.stderr.includes('FAIL');
    
    state.tests.push({
      timestamp: new Date().toISOString(),
      pattern,
      quick,
      race,
      success
    });
    
    res.json({
      success,
      output: result.stdout,
      error: result.stderr
    });
    
  } catch (error) {
    state.tests.push({
      timestamp: new Date().toISOString(),
      pattern,
      quick,
      race,
      success: false,
      error: error.message
    });
    
    logger.error('Test failed:', error);
    res.status(500).json({
      success: false,
      error: error.message
    });
  }
});

// Checkpoint management
app.post('/checkpoint/create', async (req, res) => {
  const { name = `checkpoint-${Date.now()}` } = req.body;
  
  try {
    const gitStatus = await execAsync('git status --porcelain', {
      cwd: '/workspace/terraform'
    });
    
    const gitBranch = await execAsync('git rev-parse --abbrev-ref HEAD', {
      cwd: '/workspace/terraform'
    });
    
    const checkpoint = {
      id: state.checkpoints.length,
      name,
      timestamp: new Date().toISOString(),
      gitStatus: gitStatus.stdout,
      gitBranch: gitBranch.stdout.trim(),
      terraformBuilt: await fs.access('/workspace/.artifacts/bin/terraform')
        .then(() => true)
        .catch(() => false)
    };
    
    state.checkpoints.push(checkpoint);
    
    logger.info(`Created checkpoint: ${name}`);
    res.json(checkpoint);
    
  } catch (error) {
    logger.error('Checkpoint creation failed:', error);
    res.status(500).json({ error: error.message });
  }
});

app.get('/checkpoint/list', (req, res) => {
  res.json(state.checkpoints);
});

app.post('/checkpoint/restore', async (req, res) => {
  const { id } = req.body;
  
  const checkpoint = state.checkpoints[id];
  if (!checkpoint) {
    return res.status(404).json({ error: 'Checkpoint not found' });
  }
  
  try {
    // This is simplified - in production you'd want more sophisticated state restoration
    await execAsync(`git checkout ${checkpoint.gitBranch}`, {
      cwd: '/workspace/terraform'
    });
    
    logger.info(`Restored checkpoint: ${checkpoint.name}`);
    res.json({ success: true, checkpoint });
    
  } catch (error) {
    logger.error('Checkpoint restoration failed:', error);
    res.status(500).json({ error: error.message });
  }
});

// File operations
app.post('/file/read', async (req, res) => {
  const { path: filePath } = req.body;
  
  try {
    const content = await fs.readFile(filePath, 'utf8');
    res.json({ content });
  } catch (error) {
    logger.error(`Failed to read file ${filePath}:`, error);
    res.status(500).json({ error: error.message });
  }
});

app.post('/file/write', async (req, res) => {
  const { path: filePath, content } = req.body;
  
  try {
    await fs.writeFile(filePath, content, 'utf8');
    res.json({ success: true });
  } catch (error) {
    logger.error(`Failed to write file ${filePath}:`, error);
    res.status(500).json({ error: error.message });
  }
});

app.post('/file/list', async (req, res) => {
  const { path: dirPath = '/workspace' } = req.body;
  
  try {
    const files = await fs.readdir(dirPath, { withFileTypes: true });
    const result = files.map(file => ({
      name: file.name,
      isDirectory: file.isDirectory(),
      path: path.join(dirPath, file.name)
    }));
    res.json(result);
  } catch (error) {
    logger.error(`Failed to list directory ${dirPath}:`, error);
    res.status(500).json({ error: error.message });
  }
});

// Process management
app.get('/process/list', (req, res) => {
  const processes = Array.from(state.activeProcesses.entries()).map(([id, proc]) => ({
    id,
    pid: proc.pid,
    killed: proc.killed
  }));
  res.json(processes);
});

app.post('/process/kill', (req, res) => {
  const { id } = req.body;
  
  const proc = state.activeProcesses.get(id);
  if (!proc) {
    return res.status(404).json({ error: 'Process not found' });
  }
  
  try {
    proc.kill('SIGTERM');
    state.activeProcesses.delete(id);
    res.json({ success: true });
  } catch (error) {
    logger.error(`Failed to kill process ${id}:`, error);
    res.status(500).json({ error: error.message });
  }
});

// WebSocket for real-time command output
const WS_PORT = process.env.CLAUDE_AGENT_WS_PORT || 3002;
const wss = new WebSocket.Server({ port: WS_PORT });

wss.on('connection', (ws) => {
  logger.info('WebSocket client connected');
  
  ws.on('message', async (message) => {
    try {
      const { command, cwd = '/workspace' } = JSON.parse(message);
      
      const child = spawn('bash', ['-c', command], {
        cwd,
        env: process.env
      });
      
      child.stdout.on('data', (data) => {
        ws.send(JSON.stringify({
          type: 'stdout',
          data: data.toString()
        }));
      });
      
      child.stderr.on('data', (data) => {
        ws.send(JSON.stringify({
          type: 'stderr',
          data: data.toString()
        }));
      });
      
      child.on('close', (code) => {
        ws.send(JSON.stringify({
          type: 'exit',
          code
        }));
      });
      
    } catch (error) {
      ws.send(JSON.stringify({
        type: 'error',
        error: error.message
      }));
    }
  });
  
  ws.on('close', () => {
    logger.info('WebSocket client disconnected');
  });
});

// Helper functions
async function checkCommand(command) {
  try {
    const result = await execAsync(command);
    return result.stdout.trim();
  } catch {
    return null;
  }
}

// Start server
const PORT = process.env.CLAUDE_AGENT_PORT || 3000;
app.listen(PORT, '0.0.0.0', () => {
  logger.info(`Claude Agent Server running on port ${PORT}`);
  logger.info(`WebSocket server running on port ${WS_PORT}`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  logger.info('Received SIGTERM, shutting down gracefully...');
  
  // Kill all active processes
  state.activeProcesses.forEach((proc, id) => {
    try {
      proc.kill('SIGTERM');
    } catch (error) {
      logger.error(`Failed to kill process ${id}:`, error);
    }
  });
  
  process.exit(0);
});