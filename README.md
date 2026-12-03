# gleamx playground

A project for trying [gleamx](https://github.com/abeljim/gleamx), a fork of
Gleam with Koka-style algebraic effects. See `EFFECTS.md` in the gleamx
repository for the language.

- `src/hello.gleam` is hello world. Printing performs the stdlib's ambient
  `io.Console` effect, which needs no handler but can be handled: the file
  shouts with one handler and captures output with `io.capture`. Run it with
  `gleamx run -m hello`.
- `src/gleamx_playground.gleam` reads and writes files through a `Files`
  effect and runs the same code against an in-memory file system and the real
  disk. Run it with `gleamx run`.

## Setup

The dependencies are gleamx ports of the standard library and common
packages, used by path, so clone everything side by side on the `effects`
branch:

```sh
mkdir gleamx-workspace && cd gleamx-workspace
for repo in gleamx gleam_stdlib gleam_erlang gleam_javascript gleam_json gleam_otp simplifile gleamx_playground; do
  git clone --branch effects https://github.com/abeljim/$repo.git || git clone https://github.com/abeljim/$repo.git
done

# Install the compiler as `gleamx`, with Nix (works on NixOS)...
nix profile install github:abeljim/gleamx/effects
# ...or with a recent stable Rust
cargo install --path gleamx/gleam-bin --locked

cd gleamx_playground
gleamx run                         # Erlang
gleamx run --target javascript     # JavaScript
gleamx run -m hello                # hello world
```

`gleam_erlang` and `gleam_otp` only work on the Erlang target and
`gleam_javascript` only on the JavaScript target, so import them only from
code for that target.
