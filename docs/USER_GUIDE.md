# Lien user guide

> [!WARNING]
> **Alpha, for testing only.** Production use is not recommended. Compatibility between versions is not guaranteed until 1.0.

## 1. Prepare your Mac

Install [Homebrew](https://brew.sh/) and an agent that supports the Agent Client Protocol (ACP). This guide uses **OpenCode**. Check `opencode --version` and sign in to your provider through the agent. A Lien token does not replace your provider login. Model calls may incur charges.

```sh
brew tap nmasella/lien https://github.com/nmasella/Lien-AI.git
brew install nmasella/lien/lien
lien --version
lien --help
```

If you registered the previous tap, replace the first command with `brew tap --custom-remote nmasella/lien https://github.com/nmasella/Lien-AI.git`.

To test the installation alone, stop here. For a full test, open two terminals. We’ll use port `8788` and a separate configuration directory so the test won’t change your usual Lien settings.

## 2. Terminal A: configure and start the server

```sh
export LIEN_CONFIG_DIR="$HOME/.config/lien-alpha"
mkdir -p "$LIEN_CONFIG_DIR" "$HOME/lien-test"
lien scan
lien scan --write
```

`scan` lists supported agents on your `PATH`. `scan --write` adds missing agents to `lien.toml` without overwriting existing entries. **Before starting the server**, open `$LIEN_CONFIG_DIR/lien.toml` and keep only the agents you intend to test. Both `doctor` and the server may launch configured agents.

For a first test with OpenCode alone, use this configuration. Replace the executable path with the output of `command -v opencode`. Edit existing sections instead of duplicating them.

```toml
[harnesses.opencode]
command = "/opt/homebrew/bin/opencode"
args = ["acp"]
permissions_mode = "deny"

[harnesses.opencode.model_map]
auto = "auto"
```

`deny` rejects permission requests the agent forwards to Lien. **It is not a sandbox.** The agent may run with your account’s permissions. Use a folder without sensitive data. If the agent requires a specific model, replace the value on the right of `auto` with an ID it accepts. The client still uses `opencode-auto`.

```sh
lien config validate
lien doctor
lien serve --bind 127.0.0.1:8788
```

Leave this terminal open. Lien listens only on this Mac. If `doctor` reports an error, check the executable path, provider login and ACP support before continuing.

## 3. Terminal B: check the server and create a token

```sh
export LIEN_CONFIG_DIR="$HOME/.config/lien-alpha"
BASE=http://127.0.0.1:8788
curl -fsS "$BASE/health"
```

Look for `opencode` in the response. `/health` requires no token and sends no prompt to a model. Now create a short-lived token for the test agent and working directory:

```sh
LIEN_TOKEN="$(lien auth generate --name demo --harness opencode --cwd "$HOME/lien-test" --expires 1h)"
curl -fsS "$BASE/v1/models" -H "Authorization: Bearer $LIEN_TOKEN"
```

Look for `opencode-auto`. Lien returns the secret once. These commands keep it in a shell variable. If `demo` already exists, choose a different name or run `LIEN_TOKEN="$(lien auth rotate demo --expires 1h)"`. Rotation invalidates the previous token.

## 4. Send a request

### OpenAI Chat Completions

```sh
curl -i "$BASE/v1/chat/completions" \
  -H "Authorization: Bearer $LIEN_TOKEN" \
  -H 'Content-Type: application/json' \
  -d '{"model":"opencode-auto","messages":[{"role":"user","content":"Reply only with OK. Do not use tools."}]}'
```

Expect HTTP 200 and check `choices[0].message.content`. To stream the answer, add `"stream":true` to the JSON object and use `curl -N`.

### Anthropic Messages

```sh
curl -i "$BASE/v1/messages" \
  -H "x-api-key: $LIEN_TOKEN" -H 'anthropic-version: 2023-06-01' \
  -H 'Content-Type: application/json' \
  -d '{"model":"opencode-auto","max_tokens":64,"messages":[{"role":"user","content":"Reply only with OK. Do not use tools."}]}'
```

Read the text blocks in `content`. Image inputs are not supported. Client tools require HTTP MCP support in the agent.

### Configure a client

| Setting | OpenAI | Anthropic |
|---|---|---|
| Standard SDK base URL | `http://127.0.0.1:8788/v1` | `http://127.0.0.1:8788` |
| API | Chat Completions, not Responses | Messages |
| API key | Lien token | Lien token |
| Example model | `opencode-auto` | `opencode-auto` |

If your app asks for the full endpoint, use the corresponding `curl` URL above. On macOS, `printf %s "$LIEN_TOKEN" | pbcopy` copies the token for a graphical client. Clear your clipboard afterwards. Do not configure the downstream agent to call the same Lien endpoint: that creates a loop.

### Conversations and tools

- Save the `X-ACP-Session-Id` response header and send it with subsequent requests using the same token and model. Omit it to start over. To close a session, send `DELETE /v1/sessions/{id}` with the same token.
- `X-Lien-Model-Selection: unverified` means the agent did not confirm the requested model. Check `X-Lien-Active-Model` when present.
- If your client supplies `tools`, handle `tool_calls` or `tool_use` and return results with the same identifiers and session. Do not run actions you have not authorized.

## 5. Troubleshooting

| Symptom | What to check |
|---|---|
| Connection refused | Keep terminal A open. Verify the host and port. |
| No agents | Check `lien scan`, `PATH`, `lien.toml` and `lien doctor`. |
| 401 | Check `lien auth list` and both terminals’ configuration directories. For `harness_authentication_required`, sign in through the agent. |
| 403 or unknown model | Check the token’s allowed agents and use a model from `/v1/models`. |
| 429 | Read the error code to distinguish local limits, provider quota and team budget. Honor `Retry-After` when present. |
| 501 or 504 | Try text without tools. For slow models, set `LIEN_PROMPT_TIMEOUT_SECS=120` in the server environment before restarting. |

Use `lien doctor --json` for local diagnostics. Remove secrets, private paths and message contents before [opening a public issue](https://github.com/nmasella/Lien-AI/issues).

## 6. Finish the test, upgrade or uninstall

In terminal B, run `lien auth revoke demo` and `unset LIEN_TOKEN`. Stop the server in terminal A with `Ctrl+C`.

The default configuration directory is `~/.config/lien`. To resume this test, set `LIEN_CONFIG_DIR` again in each new shell. `lien.toml` holds settings, `credentials.toml` stores token hashes, and `sessions.json` stores pending tool turns. Keep the entire directory private, including audit and budget files.

Before upgrading, stop the server and back up the directory. Then run:

```sh
brew update
brew upgrade nmasella/lien/lien
lien --version
lien config validate
```

Restart the server to use the new version. To uninstall, run `brew uninstall nmasella/lien/lien` and optionally `brew untap nmasella/lien`. Your local configuration and data remain on your Mac.
