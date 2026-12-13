# REA-GPT — Android / Termux adaptation

This repository is a working copy of the upstream REA project plus this device-focused integration layer.

## Upstream

- Original project: https://github.com/morluto/rea
- Upstream license: MIT (the original LICENSE file is retained).
- Upstream source is synchronized into this repository by `.github/workflows/import-upstream.yml`.
- The workflow records the exact upstream commit in `.rea-gpt-upstream.json`.

## What is Android-ready and what is not

The upstream package defines a `build:termux` target, so Termux is the intended Android/Linux-on-Android route. This does **not** mean every optional desktop tool (Hopper, IDA, desktop Ghidra integrations, native Windows/macOS components, or desktop computer-control features) runs on Android.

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

The MCP command above starts a local stdio server. It verifies the local server process but does **not** automatically connect the phone's Termux process to the ChatGPT Android app.

## Connect a private REA MCP server with OpenAI Secure MCP Tunnel

The preferred private-network path is OpenAI Secure MCP Tunnel. It uses an outbound HTTPS connection from the phone; it does not require a public listener, a Vercel deployment, Cloudflare, or opening an inbound port on the phone.

### Requirements and product limitation

- Create a tunnel in the OpenAI Platform Tunnels settings: https://platform.openai.com/settings/organization/tunnels
- Associate the tunnel with the ChatGPT workspace that will use it.
- Create a **Runtime API key** whose principal has Tunnels Read + Use permission for that tunnel. Do not use an Admin API key as the long-running runtime key.
- The user must keep the Termux tunnel process running while using the connection.
- ChatGPT custom MCP server setup is currently available on ChatGPT web, not in the ChatGPT Android/iOS mobile app. Use ChatGPT on the web to add the custom MCP server. This is a product limitation, not a REA build failure.

### Termux helper

After the REA project is installed and its CLI works:

1. Install the helper prerequisites if missing:

   ```sh
   pkg install curl unzip coreutils
   ```

2. Download and verify the official OpenAI tunnel-client release for the phone's Linux ARM64 architecture:

   ```sh
   bash android/rea-openai-tunnel.sh install
   ```

   The helper pins release `v0.0.23` and verifies the published SHA-256 checksum before installing the binary under `~/.local/bin`. The Linux ARM64 release is not an Android-specific build; actual execution and DNS behavior must be validated on the device.

3. Create the local profile. The helper asks for the Tunnel ID, but never asks for a secret at this step:

   ```sh
   bash android/rea-openai-tunnel.sh init
   ```

4. Start the tunnel. The Runtime API key is requested with hidden terminal input and is held only in the process environment; it is not written into the repository or the profile by this helper:

   ```sh
   bash android/rea-openai-tunnel.sh run
   ```

Keep this process running. Do not paste API keys into ChatGPT messages, screenshots, GitHub files, or shell command arguments. Do not commit local tunnel profiles.

### ChatGPT web connection

While the tunnel client is running and healthy:

1. Open ChatGPT on the web and go to Settings → Connectors (or Plugins, depending on the UI rollout).
2. Choose Add custom MCP server and select **Tunnel** as the connection type.
3. Select or enter the same Tunnel ID, configure authentication as required by the workspace, review the security warning, and create the connection.
4. Install the resulting app/connector and test a safe, read-only REA tool call.

The phone's Termux process must remain online and the tunnel client must keep polling. If the phone sleeps, Android kills Termux, or the network disconnects, the connection stops until the client is restarted.

## Alternative: public HTTPS MCP endpoint

A public remote MCP endpoint is another possible deployment model, but it requires a stable HTTPS endpoint, authentication, and a server that can reach the REA process. Do not expose the local MCP server without authentication. The included `mcp-http` helper binds only to `127.0.0.1`, so it is not directly reachable from OpenAI's cloud.

## First validation checklist

- [ ] Upstream synchronization completed and `.rea-gpt-upstream.json` exists.
- [ ] Termux Node version satisfies `package.json`.
- [ ] `npm ci` completes on the device.
- [ ] `npm run build:termux` completes on the device (or CI build artifacts are installed).
- [ ] REA CLI help starts.
- [ ] MCP stdio server starts locally.
- [ ] Android-compatible analysis tools are installed and tested individually.
- [ ] OpenAI tunnel ID is associated with the intended ChatGPT workspace.
- [ ] Runtime key has Tunnels Read + Use and is entered only locally.
- [ ] tunnel-client reports healthy/ready and ChatGPT web completes a safe MCP tool call.

## Safety and authorization

Use REA only on applications, devices, accounts, networks, and files you own or are explicitly authorized to assess. Keep test artifacts and captured data private; do not commit credentials, tokens, APKs containing private data, or user information.
