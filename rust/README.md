# Rocksky Rust SDK — demo

```sh
cargo run
```

Installs the [`rocksky-sdk`](https://crates.io/crates/rocksky-sdk) crate. Add
`features = ["dedup", "jetstream"]` for the local index + firehose sync.

## Remote player + controller

Two authenticated examples exercise the WebSocket remote control (behind the
`remote-player` feature, already enabled in `Cargo.toml`). Both require a
`ROCKSKY_TOKEN` env var set to a Rocksky access token, and exit early if it is
unset.

```sh
# player: advertises a fake track, obeys commands from any controller/miniplayer
ROCKSKY_TOKEN=<jwt> cargo run --example remote_player

# controller: lists your devices and pauses the first one it sees
ROCKSKY_TOKEN=<jwt> cargo run --example remote_controller
```
