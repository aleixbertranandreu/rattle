# Using Rattle from an External Bazel Module

This guide documents the recommended layout and practical gotchas for embedding a formally verified Rattle crate inside an existing repository (Python, Go, Rust, or TypeScript) via Bazel Bzlmod.

## 1. Install the Compiler (Prebuilt x86-64 Linux)

Instead of spending 4–6 hours bootstrapping from source, pull the SHA-256-verified Stage 4 == Stage 5 O3 binary from this fork's Releases:

```sh
git clone --depth 1 https://github.com/aleixbertranandreu/rattle.git ~/tools/rattle
(cd ~/tools/rattle/rattle && ./scripts/install-prebuilt.sh)
```

## 2. Minimal External Module Layout

```text
my-verified-core/
├── .bazelversion          # 9.3.1 (matches rattle/.bazelversion)
├── MODULE.bazel
├── verified_lib/
│   ├── BUILD.bazel        # rattle_library + rattle_test
│   ├── src/lib.rt         # pure #![targets("x86_64-linux")] #[total] functions
│   ├── specs/Lib.antt     # AnTT specifications
│   └── proofs/Lib.antt    # default_tactic + standalone theorems
└── cli/
    ├── BUILD.bazel        # rattle_binary(..., o3 = True)
    ├── proofs/Lib.antt    # required when calling library functions with `requires`
    └── src/main.rt        # thin #![dialect(Rust)] I/O shell
```

### `MODULE.bazel`

```starlark
module(name = "my_verified_core", version = "0.1.0")

bazel_dep(name = "rattle")
local_path_override(
    module_name = "rattle",
    path = "../path/to/rattle/rattle",
)
```

To keep machine-specific paths out of git, override the module path at build time:

```sh
bazel build --override_module=rattle="$HOME/tools/rattle/rattle" //verified_lib:all //cli:all
```

## 3. Practical Gotchas Worth Knowing

1. **Never name your library target `core`:** Rattle identifies crates by target name alone (`bazel/rules.bzl`), and `@rattle//library/core` already owns `core`. Name your crate `my_core` or `domain_core` instead.
2. **Pin `#![targets("x86_64-linux")]` on pure libraries:** Without it, proof obligations must hold for 32-bit `usize` too.
3. **`#![dialect(Rust)]` binaries calling `requires`-guarded functions:** Even when a CLI binary uses `#![dialect(Rust)]`, calling a proved library function that has a `requires` clause generates a proof obligation in the caller. Add a 4-line `cli/proofs/Lib.antt` exporting `default_tactic`:
   ```antt
   from RattleGenerated.Prelude use ThisTarget
   mod proofs ⦃this_target : ThisTarget⦄ where

   pub from Rattle.core.specs.Lemmas.Auto use auto as default_tactic
   ```
4. **Separate verified pure logic from I/O shells:** Keep all security-critical or mathematical logic in `#![total]` libraries (`rattle_library`), and put `std::io` / line-protocol framing in a thin `rattle_binary(..., o3 = True)` wrapper. That gives your core crate the strongest possible verdict while keeping integration with Python/Node/Go trivial via a persistent `stdin`/`stdout` pipe.
