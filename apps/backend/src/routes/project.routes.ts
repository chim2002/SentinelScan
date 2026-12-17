import { Router } from 'express';
import { validate } from '../middleware/validate.middleware.js';
import { createProjectSchema } from '../schemas/project.schema.js';
import { sendSuccess } from '../utils/api-response.js';

const router = Router();

router.post('/', validate(createProjectSchema), (req, res) => {
  const { name, description } = res.locals.validated.body;

  return sendSuccess(res, 201, 'Project input validated successfully', {
    name,
    description,
  });
});

export default router;
