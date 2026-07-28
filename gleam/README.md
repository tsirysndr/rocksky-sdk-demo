# Rocksky Gleam SDK — demo

Installs [`rocksky`](https://hex.pm/packages/rocksky) from Hex.

## AppView tour (no auth)

A read-only tour of the AppView read queries:

```sh
gleam run
```

## Remote player + controller (needs a token)

Both examples require a Rocksky access token in the `ROCKSKY_TOKEN`
environment variable. They exit with a clear message if it is unset.

Run a controllable **remote player** — advertises a now-playing track and
prints every command a controller sends:

```sh
ROCKSKY_TOKEN=... gleam run -m remote_player
```

Run a **remote controller** — observes your devices and, on the first one it
sees, makes it primary and pauses it:

```sh
ROCKSKY_TOKEN=... gleam run -m remote_controller
```
