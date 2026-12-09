import { saveAbout, getAbout } from "../controllers/aboutController.js";
import { authenticate } from "../middlewares/authMiddleware.js";
import { authorizeRoles } from "../middlewares/roleMiddleware.js";

const aboutRoutes = async (fastify) => {
  fastify.get('/', getAbout);
  fastify.post('/', {
    schema: { body: {} },
    preHandler: [authenticate, authorizeRoles('Administrador')],
  }, saveAbout);
};

export default aboutRoutes;
