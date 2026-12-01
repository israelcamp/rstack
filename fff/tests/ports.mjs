// Requires npm install and permission to listen on localhost.
import assert from "node:assert/strict"
import { spawn } from "node:child_process"
import { once } from "node:events"
import { mkdtemp, mkdir, writeFile, rm } from "node:fs/promises"
import { createServer } from "node:net"
import { tmpdir } from "node:os"
import path from "node:path"

const repo = path.resolve(import.meta.dirname, "..")
const temporary = await mkdtemp(path.join(tmpdir(), "claude-fff-ports-"))
const blockers = []
const children = []

async function startServer(project) {
  const child = spawn(process.execPath, [path.join(repo, "server.mjs"), project])
  children.push(child)
  let log = ""
  return new Promise((resolve, reject) => {
    const timer = setTimeout(() => reject(new Error(`Startup timed out: ${log}`)), 40000)
    child.stderr.on("data", (chunk) => {
      log += chunk
      const ready = log.match(/FFF search ready on (http:\/\/127\.0\.0\.1:\d+)/)
      if (ready) {
        clearTimeout(timer)
        resolve(ready[1])
      }
    })
    child.once("error", (error) => { clearTimeout(timer); reject(error) })
    child.once("exit", (code) => {
      clearTimeout(timer)
      reject(new Error(`Server exited (${code}): ${log}`))
    })
  })
}

try {
  // Reserve consecutive ports to exercise repeated retries, not just one collision.
  for (const port of [43871, 43872]) {
    const blocker = createServer()
    blockers.push(blocker)
    blocker.listen(port, "127.0.0.1")
    await once(blocker, "listening")
  }
  const projectA = path.join(temporary, "project A")
  const projectB = path.join(temporary, "project B")
  await mkdir(projectA)
  await mkdir(projectB)
  await writeFile(path.join(projectA, "only-project-A.txt"), "A")
  await writeFile(path.join(projectB, "only-project-B.txt"), "B")
  const first = await startServer(projectA)
  const second = await startServer(projectB)
  assert.equal(first, "http://127.0.0.1:43873")
  assert.equal(second, "http://127.0.0.1:43874")
  for (const [url, filename] of [[first, "only-project-A.txt"], [second, "only-project-B.txt"]]) {
    const response = await fetch(`${url}/search`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ query: "only-project" }),
    })
    assert.equal(response.status, 200)
    assert.equal(await response.text(), filename)
  }

  // A real launcher must use its own server's port in the picker command.
  const bin = path.join(temporary, "bin")
  await mkdir(bin)
  await writeFile(path.join(bin, "claude"), `#!/usr/bin/env node
import { execFileSync } from "node:child_process";
const settings = JSON.parse(process.argv[3]);
const command = settings.fileSuggestion.command;
const results = execFileSync("/bin/bash", ["-c", command], { input: '{"query":"only-project"}', encoding: "utf8" });
console.log(JSON.stringify({ command, results }));
`, { mode: 0o755 })
  const launcher = spawn("/bin/bash", [path.join(repo, "claude-fff.sh")], {
    cwd: projectA,
    env: { ...process.env, PATH: `${bin}${path.delimiter}${process.env.PATH}` },
  })
  children.push(launcher)
  let output = ""
  let errors = ""
  launcher.stdout.on("data", (chunk) => { output += chunk })
  launcher.stderr.on("data", (chunk) => { errors += chunk })
  const [status] = await once(launcher, "exit")
  assert.equal(status, 0, errors)
  const { command, results } = JSON.parse(output)
  assert.match(command, /127\.0\.0\.1:43875\/search/)
  assert.equal(results, "only-project-A.txt")
  // Successful rebinding proves the launcher cleaned up its selected port.
  const released = createServer()
  blockers.push(released)
  released.listen(43875, "127.0.0.1")
  await once(released, "listening")
  console.log("Port retries, concurrent project isolation, picker settings, and cleanup passed.")
} finally {
  for (const child of children) {
    if (child.exitCode === null && child.signalCode === null) {
      child.kill("SIGTERM")
      await once(child, "exit")
    }
  }
  await Promise.all(blockers.map((server) => new Promise((resolve) => server.close(resolve))))
  await rm(temporary, { recursive: true, force: true })
}
