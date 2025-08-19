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

console.error('Terraform Helper MCP server running');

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
          description: 'Check Terraform environment status',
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

      switch (name) {
        case 'terraform_status':
          return await this.checkTerraformStatus();
        case 'terraform_version':
          return await this.getTerraformVersion();
        case 'go_version':
          return await this.getGoVersion();
        case 'docker_status':
          return await this.getDockerStatus();
        default:
          throw new Error(`Unknown tool: ${name}`);
      }
    });
  }

  async checkTerraformStatus() {
    try {
      // Check if Terraform directory exists
      const dirExists = await fs.access(TERRAFORM_PATH)
        .then(() => true)
        .catch(() => false);

      // Check if binary exists
      const binExists = await fs.access(TERRAFORM_BIN)
        .then(() => true)
        .catch(() => false);

      // Get git status if directory exists
      let gitStatus = 'unknown';
      if (dirExists) {
        try {
          const { stdout } = await execAsync('git status --short', { cwd: TERRAFORM_PATH });
          gitStatus = stdout.trim() || 'clean';
        } catch (e) {
          gitStatus = 'error: ' + e.message;
        }
      }

      return {
        content: [
          {
            type: 'text',
            text: JSON.stringify({
              terraform_dir: dirExists ? 'exists' : 'not found',
              terraform_bin: binExists ? 'exists' : 'not found',
              git_status: gitStatus,
              paths: {
                source: TERRAFORM_PATH,
                binary: TERRAFORM_BIN,
              },
            }, null, 2),
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Error checking Terraform status: ${error.message}`,
          },
        ],
      };
    }
  }

  async getTerraformVersion() {
    try {
      const binExists = await fs.access(TERRAFORM_BIN)
        .then(() => true)
        .catch(() => false);

      if (!binExists) {
        return {
          content: [
            {
              type: 'text',
              text: 'Terraform binary not found at ' + TERRAFORM_BIN,
            },
          ],
        };
      }

      const { stdout } = await execAsync(`"${TERRAFORM_BIN}" version`);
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
            text: `Error getting Terraform version: ${error.message}`,
          },
        ],
      };
    }
  }

  async getGoVersion() {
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
            text: `Error getting Go version: ${error.message}`,
          },
        ],
      };
    }
  }

  async getDockerStatus() {
    try {
      // Check Docker version
      const { stdout: dockerVersion } = await execAsync('docker --version');
      
      // Check running containers
      const { stdout: containers } = await execAsync('docker ps --format "table {{.Names}}\\t{{.Status}}"');
      
      // Check specific container
      let devContainerStatus = 'not found';
      try {
        const { stdout } = await execAsync('docker ps --filter name=dev-env-terraform --format "{{.Status}}"');
        devContainerStatus = stdout.trim() || 'not running';
      } catch (e) {
        devContainerStatus = 'error checking';
      }

      return {
        content: [
          {
            type: 'text',
            text: JSON.stringify({
              docker_version: dockerVersion.trim(),
              dev_container: devContainerStatus,
              running_containers: containers.trim(),
            }, null, 2),
          },
        ],
      };
    } catch (error) {
      return {
        content: [
          {
            type: 'text',
            text: `Error checking Docker status: ${error.message}`,
          },
        ],
      };
    }
  }

  async run() {
    const transport = new StdioServerTransport();
    await this.server.connect(transport);
    console.error('Terraform Helper MCP server ready');
  }
}

// Start server
const server = new TerraformHelperServer();
server.run().catch(console.error);