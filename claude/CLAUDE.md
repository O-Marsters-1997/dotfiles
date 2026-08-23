@RTK.md

# Shell aliases

`add-alias` is on PATH (`~/.dotfiles/zsh/scripts/add-alias`). Use it to add a zsh
alias — never hand-edit `~/.dotfiles/zsh/aliases/*.sh`.

```
add-alias [-f <alias-file>] <name> <command...>   # default file: aliases/misc.sh
add-alias gs 'git status -sb'
add-alias -f docker dps 'docker ps'
```

# Writing prose

Before writing any user-facing prose, load the `unslop` skill: PR titles and
bodies, READMEs, docs, commit messages, issue text, and messages to a human.
Not for code, config, or logs.
