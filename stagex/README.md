# StageX build

This directory is a StageX `user` package definition for the native Linux
artifact. It targets StageX commit `9bdf430d09ce2ba53932df0182faef00d4feecd1`;
`stagex.lock` records the expected amd64 dependency-image digests from that
revision.

Copy this directory to `packages/user/stack-wallet-mwebd` in a checkout of
that StageX revision, add it to the Git index, then run:

```sh
make fetch PKG=stack-wallet-mwebd
make user-stack-wallet-mwebd NOCACHE=1
python3 src/package-digests.py user-stack-wallet-mwebd
```

Repeat the last two commands on an independent builder and compare the image
digest. StageX replaces the image names in `Containerfile` with its
content-addressed OCI build contexts. The source archive is SHA-256 locked,
Go modules are resolved by `go.sum`, and the actual compile step has no
network access.
