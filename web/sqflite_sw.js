self.importScripts("https://unpkg.com/sql.js@1.6.2/dist/sql-wasm.js");

self.initCache = function initCache(options) {
  return Promise.resolve();
};

self.onmessage = function (event) {
  // Minimal dummy to prevent hanging if worker is checked
  console.log("Worker received message", event);
};
