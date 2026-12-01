# git

## Machine-local settings

The global git config includes `~/.config/git/config.local` last, after the
1Password signing include, so settings there win. Git skips the include when the
file is absent. The file is not managed by this repository; create it by hand
on machines that need it.

## Agent signing

AI agents commit from their own working directories (for example
`~/.claude-worktrees/`). Signing those commits with 1Password stops them
whenever 1Password is locked, so they can be signed with a separate key held by
[Secretive](https://github.com/maxgoedjen/secretive) (installed by
`darwin.nix`) instead. Everything else keeps signing with 1Password.

The key and the agent directories are machine-specific, so this repository
ships no agent signing settings. To enable it, create the following files.
`<DIR>` stands for an agent directory; repeat the per-directory entries for
each one.

1. Create a key in Secretive (without authentication) and register its public
   key on GitHub as a Signing Key.

2. `~/.config/git/agent_signing.pub` — the public key:

   ```sh
   SSH_AUTH_SOCK="$HOME/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh" \
     ssh-add -L > ~/.config/git/agent_signing.pub
   ```

   Keep only the line of the key you created if the agent holds several.

3. `~/.local/bin/agent-ssh-sign` (executable) — a signing program that always
   talks to the Secretive agent, whatever `SSH_AUTH_SOCK` the caller has:

   ```sh
   #!/bin/sh
   export SSH_AUTH_SOCK="$HOME/Library/Containers/com.maxgoedjen.Secretive.SecretAgent/Data/socket.ssh"
   exec /usr/bin/ssh-keygen "$@"
   ```

4. `~/.config/git/agent_signing.gitconfig` — the signing settings for agents.
   `user.signingkey` must be a path: git does not take an `ecdsa-...` string as
   a literal key.

   ```gitconfig
   [user]
     signingkey = /Users/<you>/.config/git/agent_signing.pub
   [gpg "ssh"]
     program = /Users/<you>/.local/bin/agent-ssh-sign
   ```

5. `~/.config/git/config.local` — applies the settings to repositories cloned
   under an agent directory:

   ```gitconfig
   [includeIf "gitdir:<DIR>/"]
     path = ~/.config/git/agent_signing.gitconfig
   ```

   Linked worktrees never match `gitdir:` (their git dir lives inside the main
   repository). Step 6 covers them.

6. `~/.config/worktree-setup/agent-signing-dirs` — the agent directories, one
   per line (`~/` is expanded). `setup-worktree.sh` includes
   `agent_signing.gitconfig` as per-worktree config in worktrees created under
   them; see [worktree-setup](../worktree-setup/README.md#agent-signing).

   ```
   <DIR>
   ```

7. `~/.config/jj/conf.d/agent-signing.toml` — the same for jj, which loads
   `conf.d/*.toml` after `config.toml`:

   ```toml
   [[--scope]]
   --when.repositories = ["<DIR>"]
   [--scope.signing]
   key = "~/.config/git/agent_signing.pub"
   backends.ssh.program = "/Users/<you>/.local/bin/agent-ssh-sign"
   ```

8. Optional: to verify agent signatures locally (`git log --show-signature`),
   add the key to an allowed signers file and point git at it from
   `config.local`:

   ```sh
   cp ~/.config/git/allowed_signers ~/.config/git/allowed_signers.local
   echo "nagata@handlena.me $(cat ~/.config/git/agent_signing.pub)" >> ~/.config/git/allowed_signers.local
   ```

   ```gitconfig
   [gpg "ssh"]
     allowedSignersFile = ~/.config/git/allowed_signers.local
   ```

To check, sign with the program directly:

```sh
echo test | ~/.local/bin/agent-ssh-sign -Y sign -n git -f ~/.config/git/agent_signing.pub
```

`-----BEGIN SSH SIGNATURE-----` in the output means it works. Then, in an agent
worktree, `git config --show-origin user.signingkey` should point at
`agent_signing.pub`.
