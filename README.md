# hyfetch-live

A **live-updating** build of [hyfetch](https://github.com/hykilpikonna/hyfetch) — the LGBTQ+ pride-flag system fetch tool. It adds a `--live` flag that redraws the fetch output in place on a fixed interval, so values like uptime, memory, and battery update in real time without the screen scrolling.

This repository does **not** fork the whole of hyfetch. It's a small patch on top of upstream plus a build pipeline, so it stays easy to read and to keep in sync. The actual program is hyfetch; the only change is the added live mode.

```
hyfetch-live --live                 # refresh every 2 seconds (default)
hyfetch-live --live --live-interval 1   # refresh every second
```

Press **q**, **Esc**, or **Ctrl+C** to quit. It reads your existing `~/.config/hyfetch.json`, so your preset, colors, and backend are unchanged.

## Requirements

- **[fastfetch](https://github.com/fastfetch-cli/fastfetch)** must be installed and on your `PATH`. Live mode drives fastfetch under the hood and only supports the fastfetch backend. Install it from your package manager (`pacman -S fastfetch`, `apt install fastfetch`, `brew install fastfetch`, …).
- That's the only runtime dependency. The released Linux binaries are **statically linked** (musl), so there is no glibc version requirement — they run on any Linux distro.

You do **not** need Rust, Python, or the system `hyfetch` installed to run a released binary.

## Install

### Quick install script (Linux / macOS)

```sh
curl -fsSL https://raw.githubusercontent.com/its-diht/hyfetch-live/main/install.sh | sh
```

This downloads the right binary for your OS/CPU from the latest release, makes it executable, and installs it to `~/.local/bin/hyfetch-live`. Make sure `~/.local/bin` is on your `PATH`.

### Manual download

Grab the binary for your platform from the [latest release](https://github.com/its-diht/hyfetch-live/releases/latest):

| Platform | Asset |
|----------|-------|
| Linux x86-64 | `hyfetch-live-x86_64-unknown-linux-musl` |
| Linux ARM64 | `hyfetch-live-aarch64-unknown-linux-musl` |
| macOS Apple Silicon | `hyfetch-live-aarch64-apple-darwin` |
| macOS Intel | `hyfetch-live-x86_64-apple-darwin` |
| Windows x86-64 | `hyfetch-live-x86_64-pc-windows-msvc.exe` |

Then:

```sh
chmod +x hyfetch-live-*        # Linux/macOS only
install -Dm755 hyfetch-live-* ~/.local/bin/hyfetch-live
```

## Build from source

You need a current Rust toolchain (via [rustup](https://rustup.rs)) and `git`.

```sh
git clone https://github.com/hykilpikonna/hyfetch ~/src/hyfetch
cd ~/src/hyfetch
git apply /path/to/hyfetch-live-rust.patch

# native (dynamically linked to your system libc):
cargo build --release
install -Dm755 target/release/hyfetch ~/.local/bin/hyfetch-live

# or a portable static binary (recommended for sharing):
rustup target add x86_64-unknown-linux-musl
cargo build --release --target x86_64-unknown-linux-musl
install -Dm755 target/x86_64-unknown-linux-musl/release/hyfetch ~/.local/bin/hyfetch-live
```

The patch is pinned in CI to a specific upstream commit (see `.github/workflows/release.yml`) so it always applies cleanly.

## What the patch does

It touches three files under `crates/hyfetch/src/`:

- `cli_options.rs` — adds `--live` and `--live-interval SECONDS` (default 2).
- `neofetch_util.rs` — adds `run_live()` (an alternate-screen redraw loop using `crossterm`) and a captured fastfetch runner.
- `bin/hyfetch.rs` — routes to `run_live()` when `--live` is passed.

No dependencies are added beyond crates hyfetch already uses (`crossterm`, `tempfile`).

## License & credits

hyfetch is MIT-licensed. This project keeps that license and the upstream copyright notice — see [LICENSE](LICENSE). All credit for hyfetch goes to [hykilpikonna](https://github.com/hykilpikonna) and contributors, and to [Dylan Araps](https://github.com/dylanaraps) for neofetch, from which it descends. The `--live` addition is the only original contribution here.
