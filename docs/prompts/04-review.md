# Prompt 04 — Review before the pull request

> Use on your branch before opening a PR. Best run in a **new chat/session** so the reviewer
> doesn't "remember" writing the code. Paste the review into the PR description.

```text
You are reviewing my branch, not writing code. Do not edit files.

Read AGENTS.md, docs/architecture.md, every file in .agents/rules/, and the spec(s)
this branch implements. Then review the diff against main (git diff main...HEAD).

Report as a table: file · line · problem · severity (blocker / should fix / nit) · fix.

Check, in this order:
1. Spec: every acceptance criterion met? Anything built that is NOT in the spec?
2. Layers: any import that breaks the rule (domain importing Flutter/Firebase,
   presentation importing data or Firebase)?
3. State: loading / empty / error / success handled on every screen? Emits after close?
4. Errors: Firebase exceptions mapped to Failure? Any raw exception reaching the UI?
5. Tests: a success and a failure test for every use case and Cubit? Do tests actually
   fail if the code is wrong?
6. Firebase / AI: hardcoded model name? Data sent to the model beyond title + content?
   Security assumptions?
7. Readability: dead code, print(), dynamic, widgets over ~60 lines.

End with: "Ready to merge: yes / no" and the 3 most important fixes.
```
