# 016. Claude Code Ran 24 Agents. Nobody Asked.

Someone asked Claude Code for three helper agents. Twenty-four ran, and only four reported back: about 897k tokens, 725k of them for answers that never arrived ([#82565](https://github.com/anthropics/claude-code/issues/82565)). Helpers (subagents) can start helpers of their own, three levels deep by default.

This folder has the limits from the video:

1. **Two settings.** One limits how deep helpers can go, the other how many run at once.
2. **A helper that cannot hire.** Its definition takes the `Agent` tool away.
3. **A task template.** A helper sees only the note you give it, so the note has to carry the goal, the limits and what not to touch.

## Files

| Path | What it is |
| --- | --- |
| [`.claude/settings.json`](.claude/settings.json) | `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=1` (no nesting) and `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS=5`. |
| [`.claude/agents/researcher.md`](.claude/agents/researcher.md) | A subagent with `disallowedTools: Agent`: it works alone and cannot start others. |
| [`TASK_TEMPLATE.md`](TASK_TEMPLATE.md) | Goal, limits, don't touch, report back. |
| [`test/run.sh`](test/run.sh) | Checks that both limits are set and the helper has no `Agent` tool. |

## Install

From the root of your project:

```bash
mkdir -p .claude/agents
# merge the "env" block into your existing .claude/settings.json, or copy it if you have none
cp path/to/016-claude-code-ran-24-agents/.claude/settings.json .claude/settings.json
cp path/to/016-claude-code-ran-24-agents/.claude/agents/researcher.md .claude/agents/
```

The variables can also go into your shell profile instead of `settings.json`:

```bash
export CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=1
export CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS=5
```

Restart Claude Code after changing them.

## Verify

```bash
bash path/to/016-claude-code-ran-24-agents/test/run.sh
```

The test checks the files, not your bill. To see the effect, give the same multi-part task with and without the limits and compare `/cost` (or `/usage` on a subscription) and the number of agents in the task list.

## A measured comparison

The video cites an external study, not the author's run: [Replicas, Subagents in Claude Code](https://replicas.dev/resources/subagents) (2026-11-22). For four Flask questions (Claude Code 2.1.330, Opus 5.5, three runs per variant) the medians were 598k input tokens / $0.58 / 99 s with no subagents and 807k / $1.37 / 104 s with four Explore subagents, with the same answers. Cost is an API list-price estimate, not subscription usage. It compares no subagents with four, not `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH=1`.

## What the settings do

| Setting | Default | With this folder |
| --- | --- | --- |
| `CLAUDE_CODE_MAX_SUBAGENT_SPAWN_DEPTH` | 3 levels below the main conversation | 1: subagents can't start subagents |
| `CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS` | 20 running at once | 5 |
| `disallowedTools: Agent` in a subagent | the subagent may start others while the depth allows | this subagent never can |

Neither variable can remove its limit, only change it.

## What it does not cover

- **Big jobs take longer.** With one level, work that really needs several layers is done in fewer, longer steps.
- **The cap is per session.** Five running at once still adds up over a long session. Watch `/cost`.
- **A short note is still a short note.** Limits stop the fan-out; they do not make a vague task clear. Use the template.

## Sources

- Bug report, 3 requested, 24 ran: https://github.com/anthropics/claude-code/issues/82565
- Bug report, recursive loop, $27.60: https://github.com/anthropics/claude-code/issues/69578
- Claude Code docs, subagents: https://code.claude.com/docs/en/sub-agents
- Claude Code docs, environment variables: https://code.claude.com/docs/en/env-vars
- Anthropic, How we built our multi-agent research system: https://www.anthropic.com/engineering/multi-agent-research-system
- Cognition, Don't Build Multi-Agents: https://cognition.com/blog/dont-build-multi-agents
- Replicas, Subagents in Claude Code (measured comparison): https://replicas.dev/resources/subagents
- Recursive Language Models (MIT): https://arxiv.org/abs/2512.24601
