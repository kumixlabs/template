/** @type {import('@commitlint/types').UserConfig} */
module.exports = {
  extends: ["@commitlint/config-conventional"],
  rules: {
    "type-enum": [
      2,
      "always",
      [
        "feat",
        "feature",
        "fix",
        "perf",
        "refactor",
        "revert",
        "docs",
        "build",
        "test",
        "ci",
        "style",
        "chore",
      ],
    ],
  },
};
