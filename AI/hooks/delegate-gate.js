/**
 * PreToolUse gate: send listed agents and skills to the external agent CLI.
 *
 * workflow.md says some agents and skills run in the other CLI. The model picks
 * an agent or skill by matching its description, often from inside another
 * skill, so a standing rule is easy to miss at that moment. This hook fires on
 * the call itself.
 *
 * - Claude: blocks the Agent or Skill call for a listed name.
 * - Codex: blocks a spawn of a listed agent (tool `collaborationspawn_agent`).
 *   Skills are loaded by reading SKILL.md through the shell, and reading the
 *   same file to collect inputs for a brief looks identical, so a listed skill
 *   read only gets a nudge.
 *
 * Delegated runs skip the gate. A CLI started by the other CLI inherits its
 * environment: Claude sets CLAUDECODE, and Codex sets CODEX_THREAD_ID for the
 * commands it runs.
 *
 * Fallback: a retry of the same name within RETRY_WINDOW_MS passes, so the
 * agent can do the work locally when the external CLI is unavailable.
 *
 * DELEGATED mirrors the list in AI/instructions/fragments/workflow.md.
 */

const { addContext, block, doNothing } = require("../lib/hooks/policy-result");
const { shouldNudge } = require("../lib/hooks/nudge-throttle");

const DELEGATED = new Set([
  "advisor",
  "frank",
  "researcher",
  "reviewer",
  "security-reviewer",
  "standards-reviewer",
  "deep-research",
  "simplify",
]);

const RETRY_WINDOW_MS = 10 * 60 * 1000;
const SKILL_FILE = /skills\/([a-z0-9-]+)\/SKILL\.md/g;
const CODEX_SPAWN_TOOL = "collaborationspawn_agent";

/** Whether this CLI was started by the other CLI, which makes this delegated work. */
function isDelegatedRun(host) {
  return host === "codex" ? Boolean(process.env.CLAUDECODE) : Boolean(process.env.CODEX_THREAD_ID);
}

/** The listed agent or skill name that a Claude Agent/Skill call or a Codex agent spawn targets. */
function callTarget(payload) {
  const input = payload.tool_input ?? {};
  const name = (input.subagent_type ?? input.agent_type ?? input.skill ?? "").replace(/^\//, "");
  return DELEGATED.has(name) ? name : null;
}

/** The listed skill whose SKILL.md a Codex shell command reads. */
function codexSkillTarget(payload) {
  const command = payload.tool_input?.command ?? "";
  for (const [, name] of command.matchAll(SKILL_FILE)) {
    if (DELEGATED.has(name)) return name;
  }
  return null;
}

/**
 * @param {object} payload
 * @param {"claude" | "codex"} host
 */
function evaluate(payload, host) {
  if (isDelegatedRun(host)) return doNothing();

  const route = host === "codex" ? "$cc:rescue" : "the codex:rescue skill";

  if (host === "codex" && payload.tool_name !== CODEX_SPAWN_TOOL) {
    const name = codexSkillTarget(payload);
    if (!name || !shouldNudge(payload.session_id, `delegate-${name}`)) return doNothing();
    return addContext(
      `\`${name}\` runs in the external agent CLI. If you are about to run it, delegate it with ${route} instead (see "External Agents" in your instructions). If you are only collecting inputs for a brief, continue.`,
    );
  }

  const name = callTarget(payload);
  if (!name || !shouldNudge(payload.session_id, `delegate-${name}`, { everyMs: RETRY_WINDOW_MS })) {
    return doNothing();
  }

  return block(`\`${name}\` runs in the external agent CLI. Delegate it with ${route} instead.`, [
    'Write a self-contained brief as described in "External Agents" in your instructions, write it to a file, and pass --fresh --prompt-file <path>.',
    "If delegation fails or the external CLI is unavailable, tell the user, then retry this call to run it here.",
  ]);
}

module.exports = { evaluate };
