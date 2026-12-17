import { spawn } from "node:child_process";
import http from "node:http";
import path from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const rootDir = path.resolve(__dirname, "..");
const devUrl = "http://localhost:5173";

function waitForServer(url, timeoutMs = 30000) {
  const startedAt = Date.now();
  return new Promise((resolve, reject) => {
    const check = () => {
      const req = http.get(url, (res) => {
        res.resume();
        resolve();
      });
      req.on("error", () => {
        if (Date.now() - startedAt > timeoutMs) {
          reject(new Error(`Timeout waiting for ${url}`));
          return;
        }
        setTimeout(check, 400);
      });
    };
    check();
  });
}

const isWin = process.platform === "win32";
const viteProc = spawn(
  isWin ? "npx.cmd" : "npx",
  ["vite", "--port", "5173", "--strictPort"],
  {
    cwd: rootDir,
    stdio: "inherit",
    shell: isWin,
  }
);

try {
  await waitForServer(devUrl);
  const electronEnv = {
    ...process.env,
    ELECTRON_START_URL: devUrl,
  };
  delete electronEnv.ELECTRON_RUN_AS_NODE;

  const electronProc = spawn(
    isWin ? "npx.cmd" : "npx",
    ["electron", "."],
    {
      cwd: rootDir,
      stdio: "inherit",
      shell: isWin,
      env: electronEnv,
    }
  );

  electronProc.on("close", (code) => {
    viteProc.kill();
    process.exit(code ?? 0);
  });
} catch (err) {
  console.error(err);
  viteProc.kill();
  process.exit(1);
}
