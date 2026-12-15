// Service worker for the device check page. Only same-origin pages can message
// it. It runs the check code the page sends (the same code the page runs in its
// other workers) and answers on the given port. It handles no fetches and
// caches nothing; the page unregisters it when done.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('message', e => {
  if (!e.data || typeof e.data.code !== 'string' || !e.ports[0]) return;
  self.onmessage = null;
  (0, eval)(e.data.code);
  if (self.onmessage) self.onmessage(e);
});
