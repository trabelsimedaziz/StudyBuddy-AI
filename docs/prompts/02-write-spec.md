# Prompt 02 — Write or extend a spec

> Use when you want a feature that has no spec yet, or to add your own idea to StudyBuddy.
> The agent writes the spec. **You** approve it. No code in this step.

```text
Read AGENTS.md, docs/product/overview.md, docs/product/features.md
and docs/specs/_template.md.

I want this feature: <describe it in 2–4 sentences, in your own words>.

1. Tell me if it conflicts with the "Out of scope" list or with an existing spec.
   If it does, stop and explain.
2. Ask me up to 5 questions about anything unclear (users, limits, edge cases, UI).
   Wait for my answers.
3. Write docs/specs/<feature-name>.md using the template, with:
   - acceptance criteria written as Given / When / Then, each testable
   - the exact Firestore paths, consistent with docs/architecture.md § 8
     (if the data model must change, list the change under "Open questions": don't change it)
   - the files to create per layer
4. Add the feature's rows to docs/product/features.md.

Do not write any Dart code.
```
