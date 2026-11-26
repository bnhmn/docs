# OpenCode

[OpenCode](https://opencode.ai/) is an open source AI assistant that you can use in the terminal, as
a desktop app, or in the web app. It is flexible and provider-independent: you can choose any model
and integrate your own extensions.

## Commands

```text
Connect to a provider                   /connect
Select a model                          /models
Switch mode (Plan/Build)                Shift-Tab
List available models                   opencode models
Show effective config                   opencode api get /api/config
```

## Configuration

OpenCode is configured via the [opencode.json](https://opencode.ai/docs/config/) file.

## Global Instructions

You can define global instructions for the AI, such as personal preferences, in a global
[AGENTS.md](https://opencode.ai/docs/instructions/) file.

## Skills

[Skills](https://opencode.ai/docs/skills/) are well suited for recurring tasks. A skill is a prompt
that the AI only loads when it matches the current task. Note that skills can also be easily created
by the AI itself.
