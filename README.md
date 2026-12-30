<h1>
  <a href="https://providers.dev"><picture>
    <source media="(prefers-color-scheme: dark)" srcset="media/lockup-dark.svg">
    <img alt="Provimux by providers.dev" src="media/lockup-light.svg" width="224" height="56">
  </picture></a>
</h1>

<p>
  <a href="https://github.com/ngvoicu/homebrew-tap/blob/main/Formula/provimux.rb"><img alt="Formula: provimux" src="https://img.shields.io/badge/formula-provimux-4338ca"></a>
  <a href="https://github.com/ngvoicu/provimux/releases/latest"><img alt="Latest release" src="https://img.shields.io/github/v/release/ngvoicu/provimux?label=release&amp;color=4338ca"></a>
  <a href="https://github.com/ngvoicu/provimux/blob/main/LICENSE"><img alt="License: MIT" src="https://img.shields.io/github/license/ngvoicu/provimux?color=4338ca"></a>
</p>

**One key for every AI account.**

One self-hosted, OpenAI-compatible endpoint for your AI API keys, with fallbacks, prompt caching, and cost estimates by
model and client key. This tap installs it with Homebrew.

**Provimux**, by [providers.dev](https://providers.dev), is a self-hosted AI gateway for you or your whole team. Put
your Anthropic, OpenAI, Gemini, Vertex, xAI and Meta keys, OpenRouter and any OpenAI-compatible service behind one
endpoint that speaks the OpenAI, Claude and Gemini formats, give each person their own client key, and point their
tools at it. Several keys can serve one name, tried by priority, so a rate-limited key hands the request to the next.
To keep the prompt cache in use, Provimux adds cache markers on OpenRouter, keeps each conversation on one upstream,
and forwards the longer cache lifetime on OpenAI API keys. Provimux identifies the answering account and, when it can map the
upstream request, the model it sent; the console's Savings page estimates cost by model and client key. Provimux is
an open-source (MIT) distribution of [CLIProxyAPI](https://github.com/router-for-me/CLIProxyAPI) by router-for-me,
tested against each CLIProxyAPI release.

**[Provimux](https://github.com/ngvoicu/provimux)** · the endpoint &nbsp;·&nbsp; **[provimux-ui](https://github.com/ngvoicu/provimux-ui)** · its
web console &nbsp;·&nbsp; **[providers.dev](https://providers.dev)**

Provimux adds built-in OpenRouter prompt caching, the longer prompt cache on OpenAI API keys, which key serves each
model and which one answered, model lists for API keys that can discover new models on refresh, and cost estimates by model
and client key, among [other features](https://github.com/ngvoicu/provimux/blob/main/.github/README.md#what-provimux-adds).

## Install

The formula installs the prebuilt release binary for macOS (Apple silicon, Intel) and Linux (arm64, x64).

```bash
brew install ngvoicu/tap/provimux
```

The formula needs Homebrew 6.0.12 or newer. Before the first start, open `$(brew --prefix)/etc/provimux.conf` and set
two things: `management.secret-key`, a secret you choose for the console, and at least one client key of your own
under `access.api-keys` (`[]` on fresh installs, so API requests return `401` until set; remove any placeholder keys
`your-api-key-1` to `your-api-key-3` from older configs). Then start
the service and check that the gateway accepts your client key:

```bash
brew services start provimux
curl -fsS http://127.0.0.1:8317/v1/models -H "Authorization: Bearer <your client key>"
```

A JSON list (`{"data":[],"object":"list"}` before you add a provider key) means it works. The console,
[provimux-ui](https://github.com/ngvoicu/provimux-ui), is at `http://127.0.0.1:8317/management.html` (on the same
machine; from another machine, use the server's address); sign in with your management key. Provimux downloads it by
itself. While `management.secret-key` is empty, the management API and the console are off. The full steps are in
[Homebrew](https://github.com/ngvoicu/provimux/blob/main/.github/README.md#homebrew), in Provimux's README.

To serve a team from one server, with a client key per person, see
[For a team](https://github.com/ngvoicu/provimux/blob/main/.github/README.md#for-a-team) in Provimux's README.

The config is `$(brew --prefix)/etc/provimux.conf`, created from `config.example.yaml` on first install, readable by
you alone, and never overwritten. It holds your provider keys, client keys and management key. A config from an
earlier install may be readable by other users of the machine; check and fix it with one command (the line it prints
starts with `-rw-------`):

```bash
chmod 600 "$(brew --prefix)/etc/provimux.conf" && ls -l "$(brew --prefix)/etc/provimux.conf"
```

To upgrade, `brew update && brew upgrade ngvoicu/tap/provimux`, then `brew services restart provimux`: the running
service keeps the old version until that restart. What an uninstall leaves behind, and how to remove it, is in
[Uninstall](https://github.com/ngvoicu/provimux/blob/main/.github/README.md#uninstall).

Provimux uses the same config format and auth folder (`~/.cli-proxy-api`) as CLIProxyAPI. To reuse an
existing Homebrew CLIProxyAPI setup, stop that service and point Provimux at its config:

```bash
brew services stop cliproxyapi
ln -sf "$(brew --prefix)/etc/cliproxyapi.conf" "$(brew --prefix)/etc/provimux.conf"
brew services start provimux
```

Note that `ln -sf` overwrites an existing edited `provimux.conf`, and if `cliproxyapi.conf` leaves `access.api-keys`
empty, Provimux returns `401` until you add a client key (or set `server.host: "127.0.0.1"` with
`access.allow-unauthenticated: true`).

Provimux releases track CLIProxyAPI and are published after verification; see
[Versions and releases](https://github.com/ngvoicu/provimux/blob/main/.github/README.md#versions-and-releases).

## Support

Provimux is free and stays open source (MIT). For companies that run it, providers.dev offers support plans:
**Community** (free: GitHub issues and discussions, best effort) and **Team**, **Business** and **Priority** (paid),
listed with prices and terms at
[provimux.providers.dev/support](https://provimux.providers.dev/support/). A paid plan buys a private channel and a
first reply within a stated number of business days: a reply, not a promised fix. Provimux has one
maintainer, and we say so: announced holidays pause the clock, there is no 24/7 and no uptime promise for a service
you host yourself, and the code stays MIT, so you can always fork it.

This project's GitHub **Sponsor** button goes to [the owner's GitHub Sponsors](https://github.com/sponsors/ngvoicu).
