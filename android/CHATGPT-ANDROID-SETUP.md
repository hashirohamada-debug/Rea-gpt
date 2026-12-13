# REA-GPT — Android / Termux adaptation

This repository is a working copy of the upstream REA project plus this device-focused integration layer.

## Upstream

- Original project: https://github.com/morluto/rea
- Upstream license: MIT (the original LICENSE file is retained).
- Upstream source is synchronized into this repository by `.github/workflows/import-upstream.yml`.
- The workflow records the exact upstream commit in `.rea-gpt-upstream.json`.

## What is Android-ready and what is not

The upstream package currently defines `build:termux` and `build:termux:run` scripts, so Termux is the intended Android/Linux-on-Android route. This does **not** mean every optional desktop tool (Hopper, IDA, desktop Ghidra integrations, native Windows/macOS components, or desktop computer-control features) runs on Android.

The practical Android target is the REA CLI/MCP core and Android-compatible analysis tools. Platform-specific integrations must be detected and disabled when unavailable rather than crashing the core.

## Install on Android

1. Install Termux from a trusted distribution source (prefer F-Droid or the official Termux GitHub releases; avoid obsolete Play Store builds).
2. In Termux, update packages and install the runtime prerequisites:

   ```sh
   pkg update && pkg upgrade
   pkg install git nodejs-lts python clang make cmake
   ```

3. Clone this repository and enter it:

   ```sh
   git clone https://github.com/hashirohamada-debug/Rea-gpt.git
   cd Rea-gpt
   ```

4. Check the Node.js version against the `engines` field in `package.json`. The upstream currently requires Node.js `^22.23.4 || ^24.22.1 || >=26.12.1`; use a Termux Node build that satisfies that requirement.
5. Install dependencies and run the upstream Android build path:

   ```sh
   npm ci
   npm run build:termux
   ```

6. Check the CLI:

   ```sh
   node scripts/rea.mjs --help
   node scripts/rea.mjs mcp
   ```

The MCP command above starts a local stdio server. It is useful to verify the REA server locally, but it does **not** automatically connect this phone's Termux process to the ChatGPT Android app.

## ChatGPT connection boundary

A local stdio MCP process on Android is not directly reachable by the ChatGPT mobile app. A real ChatGPT connection requires a supported remote MCP endpoint, reachable over HTTPS, with authentication and an appropriate deployment/hosting arrangement. Do not expose an unauthenticated REA server to the public internet.

Until that bridge is deployed and tested, use this repository as the source workspace and run REA locally in Termux. The included `mcp-http` helper binds only to `127.0.0.1`; it is intentionally not a public endpoint and cannot be reached by ChatGPT's cloud service from the phone. The assistant can inspect and modify repository files through the connected GitHub integration, but cannot execute Termux commands on the phone from this chat.

## First validation checklist

- [ ] Upstream synchronization completed and `.rea-gpt-upstream.json` exists.
- [ ] Termux Node version satisfies `package.json`.
- [ ] `npm ci` completes on the device.
- [ ] `npm run build:termux` completes on the device.
- [ ] REA CLI help starts.
- [ ] MCP stdio server starts locally.
- [ ] Android-compatible analysis tools are installed and tested individually.
- [ ] A secure remote MCP bridge is deployed and tested before claiming ChatGPT app connectivity.

## Safety and authorization

Use REA only on applications, devices, accounts, networks, and files you own or are explicitly authorized to assess. Keep test artifacts and captured data private; do not commit credentials, tokens, APKs containing private data, or user information.
