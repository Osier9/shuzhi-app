import { Router } from 'express';

import * as dataController from '../controllers/data_controller.js';
import { requireAuth } from '../middlewares/auth.js';

export const dataRouter = Router();

dataRouter.use(requireAuth);

dataRouter.get('/snapshot', dataController.snapshot);
dataRouter.put('/periods', dataController.savePeriods);
dataRouter.put('/apps', dataController.saveApps);
dataRouter.put('/events', dataController.saveEvents);
dataRouter.put('/settings', dataController.saveSettings);
dataRouter.post('/custom-sites', dataController.createCustomSite);
dataRouter.delete('/custom-sites/:idOrUuid', dataController.deleteCustomSite);
