import { describe, it, expect } from 'vitest';
import request from 'supertest';
import app from '../app.js';

describe('POST /api/v1/projects', () => {
  it('should create a project with valid data', async () => {
    const response = await request(app).post('/api/v1/projects').send({
      name: 'SentinelScan',
      description: 'Application security scanner',
    });

    expect(response.status).toBe(201);
    expect(response.body.success).toBe(true);
    expect(response.body.data.name).toBe('SentinelScan');
  });

  it('should reject a project name shorter than 3 characters', async () => {
    const response = await request(app).post('/api/v1/projects').send({
      name: 'AB',
    });

    expect(response.status).toBe(400);
    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('should trim whitespace from project names', async () => {
    const response = await request(app).post('/api/v1/projects').send({
      name: '  SentinelScan  ',
    });

    expect(response.status).toBe(201);
    expect(response.body.data.name).toBe('SentinelScan');
  });
});
