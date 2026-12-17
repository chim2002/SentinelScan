import { z } from 'zod';

export const createProjectSchema = z.object({
  body: z.object({
    name: z
      .string()
      .trim()
      .min(3, 'Project name must contain at least 3 characters')
      .max(100, 'Project name cannot exceed 100 characters'),

    description: z.string().trim().max(500, 'Description cannot exceed 500 characters').optional(),
  }),
});
