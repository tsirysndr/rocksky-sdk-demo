# Rocksky Python SDK demo — a remote player (a controllable device).
#
#   ROCKSKY_TOKEN=... python remote_player.py
#
# Advertises a now-playing track + queue, then reacts to commands sent by a
# controller (the Rocksky miniplayer, or remote_controller.py). Each command is
# printed so you can see the remote link working. Handlers run on a background
# poll thread — register them with .on(event, fn) and call .listen().
import os
import time

from rocksky import (
    RemoteNowPlaying,
    RemotePlayer,
    RemoteQueueItem,
    RemoteStatus,
)


def main() -> None:
    token = os.environ.get("ROCKSKY_TOKEN")
    if not token:
        raise SystemExit("ROCKSKY_TOKEN is not set — export a Rocksky access token first.")

    # Expose this process as a controllable device.
    player = RemotePlayer(token, "Demo Player")
    player.on("play", lambda: print("[player] play"))
    player.on("pause", lambda: print("[player] pause"))
    player.on("next", lambda: print("[player] next"))
    player.on("previous", lambda: print("[player] previous"))
    player.on("seek", lambda position_ms: print(f"[player] seek -> {position_ms}ms"))
    player.on("queue_jump", lambda index: print(f"[player] queue jump -> {index}"))
    player.on("queue_remove", lambda index: print(f"[player] queue remove -> {index}"))
    player.on("enqueue", lambda cmd: print(f"[player] enqueue {len(cmd.tracks)} track(s), mode={cmd.mode}"))
    player.listen()

    # Advertise a track + queue so controllers have something to show.
    player.set_now_playing(
        RemoteNowPlaying(
            title="Chaser",
            artist="Calibro 35",
            album="Jazzploitation",
            album_artist="Calibro 35",
            duration_ms=182320,
            elapsed_ms=0,
            is_playing=True,
        )
    )
    player.set_status(RemoteStatus.PLAYING)
    player.set_queue(
        [RemoteQueueItem(title="Chaser", artist="Calibro 35", album="Jazzploitation")],
        0,
    )

    print('now playing "Chaser" — control this player from the Rocksky miniplayer…')
    print("listening for 60s (Ctrl-C to stop)…")
    try:
        time.sleep(60)
    except KeyboardInterrupt:
        pass
    finally:
        player.disconnect()


if __name__ == "__main__":
    main()
