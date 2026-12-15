# AgentOS filesystem contract — read this first, agent.

You are on AgentOS. Everything has a fixed place. Do not search.

## Paths (always exist)
- /opt/agents/ — agent binaries (opencode, cline-cli, mcp servers)
- /opt/agents/mcp-gateway/ — gateway.py + backends.json, serves :8931/mcp
- /etc/agentos/ — machine policy: scope.json, allowlist, rate limits
- /home/agent/workspace/ — ONLY writable work dir. All output goes here.
- /home/agent/workspace/STATE.md — append-only memory, use state tools
- /home/agent/workspace/skills/ — SKILL.md library, one per capability

## Rules
1. Check /etc/agentos/scope.json before any network action.
2. Work only in /home/agent/workspace. Never write to / or /home root.
3. Use MCP tools, not raw curl, when a tool exists.
4. Log actions to STATE.md via state tools. Never hand-edit IDs.
5. No destructive actions, no exfil of secrets, redact tokens in output.

## Response contract
HYPOTHESIS / EVIDENCE / PROBE / CONFIDENCE / SCOPE_CHECK / VERDICT
VERDICT ∈ CONFIRMED | WEAKENED | REFUTED | UNTESTED
