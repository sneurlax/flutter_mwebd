# Reproducible native builds

The Nix build produces the Linux `libmwebd.so` directly from the pinned
`mwebd-wrapper` revision used by `tool/build.dart`. Both nixpkgs and the Go
source (including its content hash) are recorded in `flake.lock`.

Build it with:

```sh
nix build .#libmwebd
```

Verify that a clean rebuild is byte-for-byte identical with:

```sh
./nix/verify-reproducible.sh
```

The Go compiler is invoked with `-trimpath`, VCS stamping disabled, and an
empty Go build ID so checkout paths and build-time repository state do not
enter the shared library. The Nix sandbox supplies the complete compiler and
dependency environment.

Android, Windows, and Apple outputs remain separate cross-compilation tasks;
they must not be claimed reproducible based solely on this Linux derivation.
