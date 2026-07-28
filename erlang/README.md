# Rocksky Erlang SDK — demo

Uses [`rocksky_erl`](https://hex.pm/packages/rocksky_erl) from Hex.

## Prerequisites

- [Erlang/OTP](https://www.erlang.org/downloads) (`erl`, `escript`)
- [rebar3](https://rebar3.org/)

On macOS:

```sh
brew install erlang rebar3
```

## Compile & run

```sh
rebar3 compile   # fetches rocksky_erl from Hex and builds
./demo.escript   # runs the demo
```

Expected output:

```
global: 492460 scrobbles · 809 users · 402424 tracks
top tracks:
  Tame Impala - The Less I Know The Better
  Billie Eilish - BIRDS OF A FEATHER
  System Of A Down - Chop Suey!
  Chappell Roan - Good Luck, Babe!
  Gorillaz - On Melancholy Hill
song hash: 8171255408bd5ef33a18ed0a9a42dad4a38926108aef44781509348b1908e584
```

The escript loads the compiled beam files from `_build/`, so `rebar3 compile` must be run first.

## Remote control

Two more escripts show the remote player + controller over the remote-control
WebSocket. Both need a Rocksky access token (a JWT) in `ROCKSKY_TOKEN`; each
exits with a clear message if it is unset.

Compile once, then run each in its own shell:

```sh
rebar3 compile

# a controllable device that advertises a track and prints incoming commands
ROCKSKY_TOKEN=<jwt> ./remote_player.escript

# a remote UI that observes devices and, on the first one, set_primary + pause
ROCKSKY_TOKEN=<jwt> ./remote_controller.escript
```

Run `./remote_player.escript` first, then `./remote_controller.escript` in a
second shell: the controller takes over the player and pauses it, and the
player prints the `pause` command it receives.
