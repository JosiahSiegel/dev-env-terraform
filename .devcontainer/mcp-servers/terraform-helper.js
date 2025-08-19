#!/usr/bin/env node
/**
 * Terraform Helper MCP Server
 * Provides Terraform-specific assistance tools for development
 */

import { Server } from '@modelcontextprotocol/sdk/server/index.js';
import { StdioServerTransport } from '@modelcontextprotocol/sdk/server/stdio.js';
import {
  CallToolRequestSchema,
  ListToolsRequestSchema,
} from '@modelcontextprotocol/sdk/types.js';
import { exec } from 'child_process';
import { promisify } from 'util';
import fs from 'fs/promises';
import path from 'path';

const execAsync = promisify(exec);

// Environment configuration
const TERRAFORM_PATH = process.env.TERRAFORM_PATH || 'C:\\repos\\terraform';
const TERRAFORM_BIN = process.env.TERRAFORM_BIN || 'C:\\repos\\terraform\\terraform.exe';

class TerraformHelperServer {
  constructor() {
    this.server = new Server(
      {
        name: 'terraform-helper',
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

  setupHandlers() {
    // List available tools
    this.server.setRequestHandler(ListToolsRequestSchema, async () => ({
      tools: [
        {
          name: 'terraform_status',
          description: 'Check Terraform development environment status',
          inputSchema: {
            type: 'object',
            properties: {},
          },
        },
        {
          name: 'terraform_version',
          description: 'Get Terraform version information',
          inputSchema: {
            type: 'object',
            properties: {},
          },
        },
        {
          name: 'go_version',
          description: 'Check Go version',
          inputSchema: {
            type: 'object',
            properties: {},
          },
        },
        {
          name: 'docker_status',
          description: 'Check Docker and container status',
          inputSchema: {
            type: 'object',
            properties: {},
          },
        },
      ],
    }));

    // Handle tool calls
    this.server.setRequestHandler(CallToolRequestSchema, async (request) => {
      const { name, arguments: args } = request.params;

      try {
        switch (name) {
          case 'terraform_status':
            return await this.terraformStatus();
          case 'terraform_version':
            return await this.terraformVersion();
          case 'go_version':
            return await this.goVersion();
          case 'docker_status':
            return await this.dockerStatus();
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

  async terraformStatus() {
    const checks = [];
    
    // Check if Terraform source exists
    try {
      await fs.access(TERRAFORM_PATH);
      checks.push('✓ Terraform source directory exists');
    } catch {
      checks.push('✗ Terraform source directory not found');
    }
    
    // Check if built binary exists
    try {
      await fs.access(TERRAFORM_BIN);
      checks.push('✓ Terraform binary built');
    } catch {
      checks.push('✗ Terraform binary not built (run: go build)');
    }
    
    // Check Go installation
    try {
      const { stdout } = await execAsync('go version');
      checks.push(`✓ Go installed: ${stdout.trim()}`);
    } catch {
      checks.push('✗ Go not installed');
    }
    
    return {
      content: [
        {
          type: 'text',
          text: `Terraform Development Environment Status:\n\n${checks.join('\n')}`,
        },
      ],
    };
  }

  async terraformVersion() {
    try {
      // Try built binary first
      const { stdout } = await execAsync(`"${TERRAFORM_BIN}" version`);
      return {
        content: [
          {
            type: 'text',
            text: `Built Terraform:\n${stdout}`,
          },
        ],
      };
    } catch {
      // Fallback to system terraform
      try {
        const { stdout } = await execAsync('terraform version');
        return {
          content: [
            {
              type: 'text',
              text: `System Terraform:\n${stdout}`,
            },
          ],
        };
      } catch {
        return {
          content: [
            {
              type: 'text',
              text: 'Terraform not found. Build it first in the container.',
            },
          ],
        };
      }
    }
  }

  async goVersion() {
    try {
      const { stdout } = await execAsync('go version');
      return {
        content: [
          {
            type: 'text',
            text: stdout.trim(),
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: 'Go is not installed or not in PATH',
          },
        ],
      };
    }
  }

  async dockerStatus() {
    try {
      const { stdout } = await execAsync('docker ps --filter "name=terraform" --format "table {{.Names}}\\t{{.Status}}"');
      const containerInfo = stdout || 'No Terraform containers running';
      
      // Check Claude Agent
      let agentStatus = '✗ Claude Agent not accessible';
      try {
        const response = await fetch('http://localhost:3000/health');
        if (response.ok) {
          agentStatus = '✓ Claude Agent is running on port 3000';
        }
      } catch {}
      
      return {
        content: [
          {
            type: 'text',
            text: `Docker Status:\n\n${containerInfo}\n\n${agentStatus}`,
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Failed to check Docker status: ${error.message}`,
          },
        ],
      };
    }
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Terraform Helper MCP server running');
  }
}

// Start the server
const server = new TerraformHelperServer();
server.run().catch(console.error);