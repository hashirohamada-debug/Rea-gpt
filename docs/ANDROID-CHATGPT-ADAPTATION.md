# Android and ChatGPT adaptation plan

## What upstream provides

REA is a TypeScript/Node.js CLI and MCP server. Its analysis capabilities include native binaries, JavaScript/Electron applications, websites, .NET assemblies, Android packages, firmware, and recorded runtime/network activity. Individual capabilities depend on host operating system support and external analysis providers.

## Android feasibility lanes

### Potentially portable
- TypeScript/JavaScript application logic running on a compatible Node.js runtime.
- Pure-JavaScript parsing and analysis modules.
- Android APK inspection workflows that use Android-compatible tools and libraries.

### Must be verified individually
- Node.js native addons and platform-specific binaries.
- Child-process and shell integrations.
- Ghidra, JADX, Frida, mitmproxy, browser automation, and other external providers.
- Desktop-only bridges for macOS, Windows, or Linux.

A package compiling on Android does not prove every provider works there.

## ChatGPT connectivity

The upstream `mcp.json` uses a local stdio MCP server. ChatGPT cannot launch that local command on the user's phone from an ordinary chat. A ChatGPT-compatible deployment needs a supported MCP connection/remote transport and a reachable host.

Minimum security requirements:
- TLS for network transport.
- Authentication and per-user authorization.
- Explicit allowlists for tools and target paths.
- No public unauthenticated shell or arbitrary command execution.
- Clear user approval for operations that modify files or interact with devices.
- Logs that avoid storing secrets and sensitive target data.

## First validation sequence

1. Import and pin an upstream commit.
2. Install the upstream Node.js dependencies in a supported environment.
3. Run upstream checks before changing behavior.
4. Inventory platform-specific dependencies.
5. Test the Android analysis lane with a lawful sample APK.
6. Add the remote MCP gateway only after the local server is stable.
7. Re-run conformance tests and document every unsupported capability.
