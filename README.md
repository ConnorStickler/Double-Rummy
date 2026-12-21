# Double Rummy

Family card game for web and Android. This is a fresh-history migration of the recovered game source; the retired signing key is not part of this repository.

**Current state:** migration baseline only. CI/CD workflows are intentionally withheld pending an independent security and release review. Do not publish production builds yet.

## Local tests

From the repository root, with Node.js installed:

```sh
node tests/rounds.js "$(pwd)/app/src/main/assets/engine.js"
node tests/sim.js "$(pwd)/app/src/main/assets/engine.js"
```

On Windows PowerShell, replace `$(pwd)` with `$((Get-Location).Path)` when constructing the engine path.

## Android

Open the repository in Android Studio. `prod` and `beta` are separate application flavors. Local `debug` builds do not need release signing credentials. Release signing migration is unfinished.
