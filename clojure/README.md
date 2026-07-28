# Rocksky Clojure SDK — demo

```sh
clojure -M:run
```

Installs [`app.rocksky/sdk`](https://clojars.org/app.rocksky/sdk) from Clojars.
Needs JDK 22+ (Panama FFM).

## Remote control

Two extra examples drive the remote-control API. Both need a Rocksky access
token in `ROCKSKY_TOKEN` (they exit early if it is unset).

```sh
# a controllable player: advertises a now-playing track, prints incoming commands
ROCKSKY_TOKEN=… clojure -M:remote-player

# a remote UI: prints device / now-playing / status / queue events, then makes
# the first device it sees primary and pauses it
ROCKSKY_TOKEN=… clojure -M:remote-controller
```

Run the player in one terminal and the controller in another to watch them talk.
