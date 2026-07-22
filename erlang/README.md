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
