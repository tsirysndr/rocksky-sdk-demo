# Rocksky Elixir SDK — demo

Installs [`rocksky_ex`](https://hex.pm/packages/rocksky_ex) from Hex.

```sh
mix deps.get
```

## Read-only AppView tour (no auth)

```sh
mix run demo.exs
```

## Remote control (needs a token)

The remote player + controller talk over the remote-control WebSocket and both
need a Rocksky access token (JWT) in `ROCKSKY_TOKEN`. They exit early if it's
unset.

Register a controllable device that advertises a now-playing track and prints
every command it receives:

```sh
ROCKSKY_TOKEN=<jwt> mix run remote_player.exs
```

In another terminal (same account), register a remote UI that prints device /
now-playing / status / queue events and drives the first device it sees
(`set_primary` then `pause`):

```sh
ROCKSKY_TOKEN=<jwt> mix run remote_controller.exs
```
