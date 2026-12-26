#!/usr/bin/env node
/**
 * Hook: Nudge when a source file grows large, without rewarding a bad split.
 *
 * Two limits live here rather than in prose. Above REVIEW_LINES the agent looks
 * for a natural split and may decide to leave the file alone. Above SPLIT_LINES
 * the file is too large to stay whole, so the agent plans a split. A single
 * hard cap made agents trim files to just below it, which is not a better design.
 *
 * It checks the size *after* the write lands and nudges rather than blocks — the
 * agent may be mid-refactor and about to split the file anyway. Each limit nudges
 * once per file per hour, so repeated edits do not push for a rushed split.
 *
 * Only applies to source-code extensions; docs, config, and data files aren't
 * subject to the file-size guidance.
 */

const fs = require("node:fs");
const path = require("node:path");
const { addContext, doNothing } = require("../lib/hooks/policy-result");
const { shouldNudge } = require("../lib/hooks/nudge-throttle");

/** Above this, look for a natural split. */
const REVIEW_LINES = 800;

/** Above this, plan a split. */
const SPLIT_LINES = 1200;

const SPLIT_GUIDANCE =
  "Split by responsibility into named files in the same feature directory, not into a generic utils file.";

const CODE_EXTENSIONS = new Set([
  "js",
  "jsx",
  "ts",
  "tsx",
  "mjs",
  "cjs",
  "py",
  "go",
  "rs",
  "dart",
  "java",
  "kt",
  "rb",
  "c",
  "cc",
  "cpp",
  "h",
  "hpp",
  "nix",
  "lua",
  "vue",
  "svelte",
]);

/**
 * The file path a Write/Edit/MultiEdit targeted, across Claude and Codex tool
 * shapes.
 *
 * @param {object} toolInput
 * @returns {string}
 */
function targetPathFrom(toolInput) {
  const direct = toolInput.file_path ?? toolInput.path ?? "";
  if (direct) {
    return direct;
  }

  const command = toolInput.command ?? "";
  const patched = command.match(/^\*\*\* (?:Add|Update) File: (.+)$/m);
  return patched ? patched[1] : "";
}

/**
 * Whether a path's extension is one the file-size cap applies to.
 *
 * @param {string} filePath
 * @returns {boolean}
 */
function isCodeFile(filePath) {
  const extension = path.extname(filePath).slice(1).toLowerCase();
  return CODE_EXTENSIONS.has(extension);
}

/**
 * Count the lines in a file, or null when it can't be read.
 *
 * @param {string} absolutePath
 * @returns {number|null}
 */
function lineCountOf(absolutePath) {
  try {
    const content = fs.readFileSync(absolutePath, "utf8");
    return content.split("\n").length;
  } catch {
    return null;
  }
}

/**
 * The advice for a file of this size, or null when it is within the limits.
 *
 * @param {string} target
 * @param {number} lineCount
 * @returns {{level: string, message: string}|null}
 */
function adviceFor(target, lineCount) {
  if (lineCount > SPLIT_LINES) {
    return {
      level: "split",
      message: `${target} is ${lineCount} lines, over the ${SPLIT_LINES}-line limit. Split it in this task if the split is contained and you can verify it; otherwise tell the user and propose one. ${SPLIT_GUIDANCE}`,
    };
  }
  if (lineCount > REVIEW_LINES) {
    return {
      level: "review",
      message: `${target} is ${lineCount} lines. Check whether it now has more than one responsibility. If it does, split it. If it is cohesive, leave it whole; do not trim it to get below ${REVIEW_LINES}. ${SPLIT_GUIDANCE}`,
    };
  }
  return null;
}

function evaluate(payload) {
  const target = targetPathFrom(payload.tool_input ?? {});
  if (!target || !isCodeFile(target)) {
    return doNothing();
  }

  const cwd = payload.cwd ?? process.cwd();
  const absolutePath = path.resolve(cwd, target);
  const lineCount = lineCountOf(absolutePath);
  if (lineCount === null) {
    return doNothing();
  }

  const advice = adviceFor(target, lineCount);
  if (
    !advice ||
    !shouldNudge(
      payload.session_id,
      `file-size:${advice.level}:${absolutePath}`,
    )
  ) {
    return doNothing();
  }

  return addContext(advice.message);
}

module.exports = { evaluate };
