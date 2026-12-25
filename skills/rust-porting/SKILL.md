---
name: rust-porting
description: "Incremental, behavior-preserving translation of JS/TS, Python, Go, or legacy codebases into idiomatic Rust using parity harnesses, FFI bridges, and strict gates."
---

# Rust Porting — Behavior-Preserving Codebase Translation (`BUILD`)

Never do a blind big-bang rewrite. Port **leaf-to-root, one module at a time**, keeping the existing application runnable and parity-verified at every step.

## 5-Phase Safe Translation Loop

1. **Pin Behavior First (Characterization Harness):**
   - Before writing Rust, run or write golden tests against the source module capturing real inputs, outputs, error types, rounding, null/empty handling, and edge cases (UTF-8 vs UTF-16, float extremes, timezones, ordering).
2. **Choose the Narrowest Bridge / Seam:**
   - Pick the right boundary so unported callers keep working untouched:
     - **Node / TS:** `napi-rs` native addon or `wasm-bindgen`
     - **Python:** `PyO3` + `maturin`
     - **Browser / Edge:** `wasm-bindgen` / WASI
     - **Polyglot / Process:** CLI binary, C-ABI (`extern "C"`), or local JSON-RPC / gRPC sidecar
3. **Translate Idiomatically (Preserve Semantics, Not Syntax):**
   - Map exceptions/nulls to `Result<T, E>` (`thiserror` for libraries, `anyhow` for binaries) and `Option<T>`.
   - Model invariants in types/enums and prefer borrowing (`&str`, `&[T]`) over `.clone()` soup.
   - **Hard rules:** No `.unwrap()` / `.expect()` in library code; no undocumented `unsafe` (every `unsafe` block requires a `// SAFETY:` invariant).
4. **Parity Replay & Strict Gates:**
   - Replay 100% of golden fixtures against the Rust port (exact output + error-path parity).
   - Run all Rust gates to green:
     ```bash
     cargo fmt --check && cargo clippy --all-targets -- -D warnings && cargo test
     ```
5. **Shadow, Cutover & Prune:**
   - Run shadow comparison (old vs. Rust side-by-side) on critical paths when feasible, switch callers over cleanly, then delete the legacy module only after full suite + integration checks pass.

## Source-to-Rust Pitfall Checklist

| Source Language | Subtle Trap to Verify |
| --- | --- |
| **JS / TS** | `number` is `f64`, strings are UTF-16 (Rust `str` is UTF-8), `undefined` vs `null` JSON serialization, `NaN`/`-0.0` |
| **Python** | Arbitrary-precision `int` overflow (`i64` vs `num-bigint`), exception hierarchy, dict insertion order (`IndexMap`) |
| **Go** | Zero-value defaults, slice aliasing, `nil` vs empty slice/map JSON, goroutine/channel shutdown & cancellation |
