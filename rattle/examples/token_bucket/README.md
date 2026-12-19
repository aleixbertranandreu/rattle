# Formally Verified Integer Token Bucket Rate Limiter

A pure, `#![total]`, zero-panic, overflow-free `u64` token-bucket rate limiter proved in AnTT down to x86-64 machine code.

The `u64` implementation in [`src/lib.rt`](src/lib.rt) widens the multiplication to `u128` (`((elapsed_ms as u128) * (rate_per_sec as u128)) / 1000`) to avoid overflow for arbitrary timestamps and rates — and Rattle proves that it matches the **ideal unbounded-natural-number specification** `min(capacity, min(tokens, capacity) + (elapsed_ms * rate_per_sec) / 1000)` in [`specs/Lib.antt`](specs/Lib.antt) for **every** 64-bit input.

## Theorems Proved ([`proofs/Lib.antt`](proofs/Lib.antt))

| Theorem | Guarantee |
| :--- | :--- |
| `theorem_refill_bounded` | Refilled balance never exceeds burst `capacity` |
| `theorem_refill_monotone_in_time` | `e1 <= e2` implies `refill(e1) <= refill(e2)` |
| `theorem_refill_zero_elapsed_preserves` | Zero elapsed time preserves any valid balance |
| `theorem_consume_zero_always_allows` | Zero-cost probes are always admitted |
| `theorem_consume_over_balance_denies` | Requests exceeding available tokens are always denied |
| `theorem_consume_conservation` | Admitted requests obey exact debit: `remaining + cost == tokens` |
| `theorem_consume_deny_preserves_balance` | Denied requests leave the token balance untouched |
| `theorem_step_result_bounded` | Atomic refill + consume always preserves `balance <= capacity` |

## Verify and Test

From `rattle/`:

```sh
bazel build //examples/token_bucket:token_bucket
bazel test //examples/token_bucket:token_bucket_test
```
