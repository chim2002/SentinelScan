import { Router } from 'express';
import { sendSuccess } from '../utils/api-response.js';

const router = Router();

router.get('/', (_req, res) => {
  return sendSuccess(res, 200, 'Service is healthy', {
    status: 'ok',
    service: 'sentinelscan-backend',
  });
});

export default router;
