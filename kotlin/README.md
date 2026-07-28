# Rocksky Kotlin SDK — demo

```sh
gradle run
```

Installs [`app.rocksky:rocksky-kotlin`](https://central.sonatype.com/artifact/app.rocksky/rocksky-kotlin)
from Maven Central. Needs a JDK (the published jar bundles the native library).

`gradle run` is the read-only AppView tour (no auth).

## Remote player + controller

Two authenticated examples drive the remote-control WebSocket. Both need a real
Rocksky access token in `ROCKSKY_TOKEN` and exit early if it is unset.

```sh
# expose this process as a controllable device (advertises a now-playing track,
# reacts to play / pause / next / seek / enqueue commands)
ROCKSKY_TOKEN=... gradle runRemotePlayer

# a remote UI: observe the user's players, and on the first device seen
# set_primary + pause it
ROCKSKY_TOKEN=... gradle runRemoteController
```

Run the two side by side (or run the controller against the Rocksky miniplayer)
to watch commands and state flow between them.

Either can also run via the tour's `run` task with a `mainClass` override:

```sh
ROCKSKY_TOKEN=... gradle run -PmainClass=RemotePlayerDemoKt
ROCKSKY_TOKEN=... gradle run -PmainClass=RemoteControllerDemoKt
```
