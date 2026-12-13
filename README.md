# REA-GPT — Android adaptation

This repository is the adaptation workspace for [REA: Reverse Engineer Anything](https://github.com/morluto/rea).

## Upstream and license

- Upstream: https://github.com/morluto/rea
- Upstream branch: `main`
- Upstream package: `rea-agents`
- Upstream license: MIT (see `LICENSE`)
- Upstream code and third-party components retain their original copyright and license notices.

This repository is intended to preserve upstream REA and add the minimum compatibility layer needed for an Android-hosted workflow and a ChatGPT-compatible MCP connection. It is **not yet a complete source mirror** of upstream.

## Important architecture constraint

REA is a local analysis toolchain. Its MCP server exposes tools to an AI agent, but the analysis engines and operating-system integrations still have to run in a supported host environment. ChatGPT cannot directly execute arbitrary processes on the user's Android device merely because this repository is connected to GitHub.

The adaptation therefore has two separate parts:

1. **Android runtime:** determine which REA components can run under Android/Termux and isolate components that require desktop operating systems, native libraries, or external reverse-engineering tools.
2. **ChatGPT bridge:** expose a securely reachable MCP transport through a supported remote host/connector. A local-only Termux process is not automatically reachable by ChatGPT.

## Planned work

- [ ] Import the complete upstream source history or source tree without dropping files.
- [ ] Preserve upstream LICENSE, DISCLAIMER, THIRD_PARTY_NOTICES, and all embedded third-party notices.
- [ ] Audit Node.js, native modules, subprocesses, filesystem assumptions, and Android-specific bridges.
- [ ] Establish a reproducible Termux/Android install and build path where supported.
- [ ] Keep unsupported desktop-only providers optional rather than pretending they work on Android.
- [ ] Add an authenticated MCP gateway suitable for a supported ChatGPT connection.
- [ ] Run upstream checks and Android-specific conformance tests.

## Responsible use

Use REA only for lawful research, education, interoperability, software preservation, and analysis of software you own or are authorized to examine. Respect third-party tool licenses and the terms applicable to every target application and analysis engine.

## Status

Initial adaptation workspace. No claim is made that the full upstream codebase has been imported, that Android compatibility is complete, or that ChatGPT is already connected.
