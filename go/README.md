# Rocksky Go SDK — demo

Installs `github.com/tsirysndr/rocksky/sdk/go` from the module proxy.

## AppView tour (read-only, no auth)

```sh
go run .
```

## Remote control (requires `ROCKSKY_TOKEN`)

Both examples need a Rocksky access token in `ROCKSKY_TOKEN`; they exit early if
it is unset.

Remote player — registers as a controllable device, advertises a now-playing
track, and prints each command it receives:

```sh
ROCKSKY_TOKEN=<jwt> go run ./remoteplayer
```

Remote controller — lists the user's players and prints device / now-playing /
status events as they arrive; makes the first device it sees primary and pauses
it:

```sh
ROCKSKY_TOKEN=<jwt> go run ./remotecontroller
```
