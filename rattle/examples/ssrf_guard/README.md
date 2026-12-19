# Formally Verified Anti-SSRF IPv4 / IPv6 Network Filter

A pure, `#![total]`, zero-panic IANA Special-Purpose Address Registry filter proved in AnTT down to x86-64 machine code. Designed as a reusable building block for security-critical egress guards (headless browsers, webhook dispatchers, SSRF proxies, and URL fetchers) that must guarantee non-public addresses are never contacted.

## Security Theorems Proved ([`proofs/Lib.antt`](proofs/Lib.antt))

Beyond verifying total termination, absence of panics, and exact equivalence between [`src/lib.rt`](src/lib.rt) and [`specs/Lib.antt`](specs/Lib.antt), AnTT proves 13 standalone security theorems across the full IPv4 and IPv6 address spaces:

| Theorem | Range blocked |
| :--- | :--- |
| `theorem_loopback_ipv4_blocked` | `127.0.0.0/8` |
| `theorem_rfc1918_10_blocked` | `10.0.0.0/8` |
| `theorem_rfc1918_172_blocked` | `172.16.0.0/12` |
| `theorem_rfc1918_192_blocked` | `192.168.0.0/16` |
| `theorem_cloud_metadata_blocked` | `169.254.0.0/16` (AWS/GCP/Azure link-local & IMDS) |
| `theorem_cgnat_blocked` | `100.64.0.0/10` (RFC 6598 CGNAT) |
| `theorem_multicast_and_reserved_blocked` | `224.0.0.0/4` & `240.0.0.0/4` (multicast, reserved, broadcast) |
| `theorem_ipv6_loopback_blocked` | `::1/128` |
| `theorem_ipv6_mapped_metadata_blocked` | `::ffff:169.254.0.0/112` (IPv4-mapped metadata bypass) |
| `theorem_ipv6_mapped_loopback_blocked` | `::ffff:127.0.0.0/104` (IPv4-mapped loopback bypass) |
| `theorem_ipv6_ula_blocked` | `fc00::/7` (Unique Local Addresses) |
| `theorem_ipv6_link_local_blocked` | `fe80::/10` (Link-Local) |
| `theorem_ipv6_multicast_blocked` | `ff00::/8` (Multicast) |

## Verify and Test

From `rattle/`:

```sh
bazel build //examples/ssrf_guard:ssrf_guard
bazel test //examples/ssrf_guard:ssrf_guard_test
```

To build and run the standalone O3 CLI wrapper (`cli/`):

```sh
bazel build //examples/ssrf_guard/cli:ssrf_guard_cli
printf 'V4 8 8 8 8\nV4 169 254 169 254\nPORT 443\nQUIT\n' | ./bazel-bin/examples/ssrf_guard/cli/ssrf_guard_cli
```
