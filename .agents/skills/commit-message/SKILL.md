---
name: commit-message
description:
  Create commit messages. Use this skill when creating a commit or suggesting a commit message.
---

# Commit Message

- Only commit staged changes (`git diff --cached`).
- One line, English, no body, no prefix like `feat:`.
- Pattern: `<Verb> <topic> docs`
  - `Add` for new docs, `Extend` for extending existing docs.
  - Topic = folder name in lowercase, e.g. `git`, `macos`, `certificates`.
- Examples:
  - `Extend certificates docs`
  - `Add opencode docs`
  - `Add testing overview and move load testing docs`
