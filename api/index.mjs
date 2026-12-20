import { handler } from '../server/index.mjs';

export default async function vercelHandler(req, res) {
  return handler(req, res);
}
