# Pull or merge request description

Use the user's format or the project template when available. Otherwise write a short title that names the outcome and use the following headings.

- **Summary.** Write one short paragraph that explains the purpose and outcome.
- **Changes.** List the major changes in short bullets, one idea per bullet. Group related edits by outcome and omit file-by-file detail.
- **Testing.** Give the relevant checks and observed results. If a material check could not run, state which check and why.

Omit issue references when there is no source issue. For a partial change,
shared issue, or non-default target such as `dev`, use `Refs #<number>`.
Use `Closes #<number>` only for a verified complete fix targeting the
default branch when automatic closure on merge is explicitly intended.
If unsure, use `Refs`. Reference cross-repository issues by URL.

Add a heading only when the reviewer needs distinct information to act or make a decision. Use a specific name, such as **Upgrade steps**. Omit empty sections and placeholders. Base the description on the actual candidate and verified results. Use neutral language and project terms. Keep process narration and discussion in chat. Refresh the description after material changes.
