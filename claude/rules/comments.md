# Comments

Write a comment only if it passes this test: name the specific thing a reader
would get wrong without it. If you cannot name that thing, delete the comment.

Permitted:

- **Why**, not what — the reason behind a non-obvious choice
- Non-obvious behaviour, edge cases, gotchas
- Constraints imposed by an external system, spec, or bug (`// Stripe rounds up here`)
- Required headers, pragmas, directives (`//go:build`, `# type: ignore`)
- Doc comments (godoc / JSDoc / rustdoc) on **exported** identifiers

Everything else is noise: restating the code, labelling sections, narrating
steps, echoing a name or a type.

Do not match the comment density of the file you are editing. A heavily
commented file is not licence to add more; hold this standard regardless.

## Doc comments

The exemption is for exported identifiers only. An unexported function, type,
const or var earns a comment the same way any other line does: by the test at
the top. `internal/` and `_test.go` are not public API. A file already carrying
doc comments does not license new ones.

Three lines, hard cap. Line one says what the declaration is, in one sentence.
Two further lines only if they carry a why. Anything longer belongs in the
design doc; link to it by section instead:

```go
// PRMerged reads this task's own branch's PR state, never the blocker's.
// Once GitHub says merged, that outranks every other push fact
// (docs/command-centre-design.md § The states).
```

A doc comment that only restates the signature is noise, exported or not:

```go
// Close closes the database.   <- delete
// RunOnce runs a single tick.  <- delete
```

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
