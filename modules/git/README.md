# git

## Machine-local settings

The global git config includes `~/.config/git/config.local` last, after the
1Password signing include, so settings there win. Git skips the include when the
file is absent. The file is not managed by this repository; create it by hand
on machines that need it (`agent-signing-setup` writes its agent signing part).

## Agent signing

AI agents commit from their own working directories (for example
`~/.claude-worktrees/`). Signing those commits with 1Password stops them
whenever 1Password is locked, so they can be signed with a separate,
passphrase-less key file instead. Everything else keeps signing with 1Password.

A key file is used rather than a Secure Enclave key (e.g. Secretive) because
the Secure Enclave refuses to sign while the screen is locked. The trade-off is
that anyone who can read the file can sign as the agent; it is a dedicated key,
so revoking it on GitHub is enough if it leaks.

The repository ships the parts that are the same on every machine (darwin
only):

- `~/.local/bin/agent-ssh-sign` — a signing program that signs with the key
  file only, ignoring the caller's `SSH_AUTH_SOCK` (a locked 1Password agent
  could otherwise block it).
- `~/.config/git/agent_signing.gitconfig` — the signing settings for agents
  (`user.signingkey` points at `agent_signing`, `gpg.ssh.program` at
  `agent-ssh-sign`).
- `~/bin/agent-signing-setup` — writes the machine-specific files below.

The key and the agent directories are machine-specific, so they stay out of
this repository. To enable agent signing on a machine:

1. Run `make switch`, then `agent-signing-setup`. It creates the key unless
   it already exists, asks which agent directories to cover (default
   `~/.claude-worktrees`), then writes:

   | File | Content |
   |---|---|
   | `~/.config/git/agent_signing`, `agent_signing.pub` | the key (ed25519, no passphrase) |
   | `~/.config/git/config.local` | `includeIf "gitdir:<DIR>/"` per agent directory, including `agent_signing.gitconfig` |
   | `~/.config/worktree-setup/agent-signing-dirs` | the agent directories, one per line, for [worktree-setup](../worktree-setup/README.md#agent-signing) (linked worktrees never match `gitdir:`) |
   | `~/.config/jj/conf.d/agent-signing.toml` | the same for jj, as a `[[--scope]]` on the agent directories |

   It also offers to write `~/.config/git/allowed_signers.local` (and point
   `gpg.ssh.allowedSignersFile` at it) so `git log --show-signature` can verify
   agent signatures, and to register the key on GitHub as a Signing Key with
   `gh ssh-key add`. Finally it signs a test message.

Running it again rewrites these files from the new answers; other settings in
`config.local` are kept. Existing worktrees under the agent directories pick up
the settings only after `~/.local/share/worktree-setup/setup-worktree.sh` is
run inside them.

To check by hand:

```sh
echo test | ~/.local/bin/agent-ssh-sign -Y sign -n git -f ~/.config/git/agent_signing
```

`-----BEGIN SSH SIGNATURE-----` in the output means it works. Then, in an agent
worktree, `git config --show-origin user.signingkey` should point at
`agent_signing`.
