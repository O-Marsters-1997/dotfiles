# Comments

Write a comment only if it passes this test: name the specific thing a reader
would get wrong without it. If you cannot name that thing, delete the comment.

Permitted:

- **Why**, not what — the reason behind a non-obvious choice
- Non-obvious behaviour, edge cases, gotchas
- Constraints imposed by an external system, spec, or bug (`// Stripe rounds up here`)
- Required headers, pragmas, directives (`//go:build`, `# type: ignore`)
- Public API docs (godoc / JSDoc / rustdoc) in files that already use them

Everything else is noise: restating the code, labelling sections, narrating
steps, echoing a name or a type.

Do not match the comment density of the file you are editing. A heavily
commented file is not licence to add more; hold this standard regardless.

## Example

Bad:

```ts
// Parse the hours
const hours = match[1] ? parseInt(match[1]) : 0
// Parse the minutes
const minutes = match[2] ? parseInt(match[2]) : 0
// Convert to seconds
return hours * 3600 + minutes * 60
```

Good:

```ts
const hours = match[1] ? parseInt(match[1]) : 0
const minutes = match[2] ? parseInt(match[2]) : 0
return hours * 3600 + minutes * 60
```
