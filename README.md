# Lien · ALPHA

> [!WARNING]
> **Lien is in alpha. We do not recommend using it in production.**
> **We do not guarantee compatibility between versions until 1.0 is released.** APIs, configuration and saved sessions may change. Use test data and back up your configuration before upgrading.

Lien lets apps that use OpenAI Chat Completions or Anthropic Messages talk to a coding agent on your Mac. Lien runs a local HTTP server and passes requests to your agent through the Agent Client Protocol (ACP). You supply the agent, model access and credentials.

## Install on macOS

For **Apple Silicon and Intel**, install [Homebrew](https://brew.sh/) and run:

```sh
brew tap nmasella/lien https://github.com/nmasella/Lien-AI.git
brew install nmasella/lien/lien
lien --version
```

Homebrew verifies the universal binary archive against its SHA-256 checksum. No Rust toolchain or compilation required.

**Already using the original tap?** Run `brew tap --custom-remote nmasella/lien https://github.com/nmasella/Lien-AI.git` once instead of the first command. If Lien is already installed, follow the upgrade instructions below.

For direct downloads, choose `lien-…-macos-universal.tar.gz` in [Releases](https://github.com/nmasella/Lien-AI/releases). The automatically generated source archives contain only the tap files.

## Try it

1. Install an ACP-compatible agent such as OpenCode and sign in to your provider through that agent.
2. Run `lien scan` to see which agents Lien can find.
3. Follow the **[user guide](docs/USER_GUIDE.md)** to set up a separate test profile, create a token, and send your first request.

## Upgrade

Stop the server with `Ctrl+C`, back up your configuration, then run:

```sh
brew update
brew upgrade nmasella/lien/lien
lien --version
lien config validate
```

Restart the server. If you see the wrong version, use `type -a lien` to check for another copy on your `PATH`.

## Report a problem

[Open an issue](https://github.com/nmasella/Lien-AI/issues) with the Lien version, macOS version, CPU architecture, agent version and minimal reproduction steps. **Issues are public.** Never post tokens, keys, private prompts, personal paths or full configuration files.

This repository contains the Homebrew formula and user documentation. Release archives contain the executable and license notices, not Lien’s source code.
