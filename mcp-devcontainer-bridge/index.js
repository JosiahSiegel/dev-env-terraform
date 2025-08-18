#!/usr/bin/env node

import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from '@modelcontextprotocol/sdk/types.js';

const CONTAINER_API = process.env.CONTAINER_API || 'http://localhost:3000';

class DevContainerBridge {
  constructor() {
    this.server = new Server(
      {
        name: 'devcontainer-bridge',
        version: '1.0.0',
      },
      {
        capabilities: {
          tools: {},
        },
      }
    );

    this.setupHandlers();
  }

  async fetch(url, options = {}) {
    const fetch = (await import('node-fetch')).default;
    return fetch(url, options);
  }

  setupHandlers() {
    // List available tools
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'container_exec',
          description: 'Execute command in DevContainer',
          inputSchema: {
            type: 'object',
            properties: {
              command: { type: 'string', description: 'Command to execute' },
              cwd: { type: 'string', description: 'Working directory (default: /workspace)' },
              timeout: { type: 'number', description: 'Timeout in milliseconds (default: 120000)' },
            },
            required: ['command'],
          },
        },
        {
          name: 'terraform_build',
          description: 'Build Terraform in container',
          inputSchema: {
            type: 'object',
            properties: {
              clean: { type: 'boolean', description: 'Clean build (remove existing binary)' },
            },
          },
        },
        {
          name: 'terraform_test',
          description: 'Run Terraform tests in container',
          inputSchema: {
            type: 'object',
            properties: {
              pattern: { type: 'string', description: 'Test pattern to match' },
              quick: { type: 'boolean', description: 'Run quick tests only' },
              race: { type: 'boolean', description: 'Enable race detection' },
            },
          },
        },
        {
          name: 'container_status',
          description: 'Get container status and tools availability',
          inputSchema: {
            type: 'object',
            properties: {},
          },
        },
        {
          name: 'checkpoint_create',
          description: 'Create a development checkpoint',
          inputSchema: {
            type: 'object',
            properties: {
              name: { type: 'string', description: 'Checkpoint name' },
            },
          },
        },
        {
          name: 'checkpoint_list',
          description: 'List all checkpoints',
          inputSchema: {
            type: 'object',
            properties: {},
          },
        },
        {
          name: 'checkpoint_restore',
          description: 'Restore to a checkpoint',
          inputSchema: {
            type: 'object',
            properties: {
              id: { type: 'number', description: 'Checkpoint ID' },
            },
            required: ['id'],
          },
        },
      ],
    }));

    // Handle tool execution
    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'container_exec':
            return await this.executeCommand(args);
          
          case 'terraform_build':
            return await this.buildTerraform(args);
          
          case 'terraform_test':
            return await this.runTests(args);
          
          case 'container_status':
            return await this.getStatus();
          
          case 'checkpoint_create':
            return await this.createCheckpoint(args);
          
          case 'checkpoint_list':
            return await this.listCheckpoints();
          
          case 'checkpoint_restore':
            return await this.restoreCheckpoint(args);
          
          default:
            throw new Error(`Unknown tool: ${name}`);
        }
      } catch (error) {
        return {
          content: [
            {
              type: 'text',
              text: `Error: ${error.message}`,
            },
          ],
        };
      }
    });
  }

  async executeCommand({ command, cwd = '/workspace', timeout = 120000 }) {
    try {
      const response = await this.fetch(`${CONTAINER_API}/execute`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ command, cwd, timeout }),
      });

      const result = await response.json();

      if (!response.ok) {
        throw new Error(result.error || 'Command execution failed');
      }

      return {
        content: [
          {
            type: 'text',
            text: result.stdout || result.stderr || 'Command completed',
          },
        ],
      };
    } catch (error) {
      throw new Error(`Failed to execute command: ${error.message}`);
    }
  }

  async buildTerraform({ clean = false }) {
    try {
      const response = await this.fetch(`${CONTAINER_API}/terraform/build`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ clean }),
      });

      const result = await response.json();

      if (!response.ok) {
        throw new Error(result.error || 'Build failed');
      }

      return {
        content: [
          {
            type: 'text',
            text: `✅ Terraform built successfully at ${result.path}\n\n${result.output}`,
          },
        ],
      };
    } catch (error) {
      throw new Error(`Failed to build Terraform: ${error.message}`);
    }
  }

  async runTests({ pattern, quick = false, race = false }) {
    try {
      const response = await this.fetch(`${CONTAINER_API}/terraform/test`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ pattern, quick, race }),
      });

      const result = await response.json();

      if (!response.ok) {
        throw new Error(result.error || 'Tests failed');
      }

      const status = result.success ? '✅ Tests passed' : '❌ Tests failed';
      return {
        content: [
          {
            type: 'text',
            text: `${status}\n\n${result.output}`,
          },
        ],
      };
    } catch (error) {
      throw new Error(`Failed to run tests: ${error.message}`);
    }
  }

  async getStatus() {
    try {
      const response = await this.fetch(`${CONTAINER_API}/status`);
      const status = await response.json();

      const output = [
        '🐳 DevContainer Status',
        '====================',
        `Workspace: ${status.workspace}`,
        `Terraform Source: ${status.terraform}`,
        `Terraform Built: ${status.terraformBuilt ? '✅' : '❌'}`,
        '',
        'Tools:',
        `  Go: ${status.tools.go}`,
        `  Terraform: ${status.tools.terraform || 'Not built'}`,
        `  Delve: ${status.tools.delve || 'Not available'}`,
        '',
        'Statistics:',
        `  Builds: ${status.stats.builds}`,
        `  Tests: ${status.stats.tests}`,
        `  Checkpoints: ${status.stats.checkpoints}`,
      ].join('\n');

      return {
        content: [
          {
            type: 'text',
            text: output,
          },
        ],
      };
    } catch (error) {
      throw new Error(`Failed to get status: ${error.message}`);
    }
  }

  async createCheckpoint({ name }) {
    try {
      const response = await this.fetch(`${CONTAINER_API}/checkpoint/create`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ name }),
      });

      const checkpoint = await response.json();

      return {
        content: [
          {
            type: 'text',
            text: `✅ Checkpoint created: ${checkpoint.name} (ID: ${checkpoint.id})`,
          },
        ],
      };
    } catch (error) {
      throw new Error(`Failed to create checkpoint: ${error.message}`);
    }
  }

  async listCheckpoints() {
    try {
      const response = await this.fetch(`${CONTAINER_API}/checkpoint/list`);
      const checkpoints = await response.json();

      if (checkpoints.length === 0) {
        return {
          content: [
            {
              type: 'text',
              text: 'No checkpoints found',
            },
          ],
        };
      }

      const list = checkpoints
        .map(cp => `[${cp.id}] ${cp.name} - ${cp.timestamp}`)
        .join('\n');

      return {
        content: [
          {
            type: 'text',
            text: `Checkpoints:\n${list}`,
          },
        ],
      };
    } catch (error) {
      throw new Error(`Failed to list checkpoints: ${error.message}`);
    }
  }

  async restoreCheckpoint({ id }) {
    try {
      const response = await this.fetch(`${CONTAINER_API}/checkpoint/restore`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ id }),
      });

      const result = await response.json();

      if (!response.ok) {
        throw new Error(result.error || 'Restore failed');
      }

      return {
        content: [
          {
            type: 'text',
            text: `✅ Restored to checkpoint: ${result.checkpoint.name}`,
          },
        ],
      };
    } catch (error) {
      throw new Error(`Failed to restore checkpoint: ${error.message}`);
    }
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('DevContainer Bridge MCP server running');
  }
}

const bridge = new DevContainerBridge();
bridge.run().catch(console.error);