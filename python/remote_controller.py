# Rocksky Python SDK demo — a remote controller (a remote UI).
#
#   ROCKSKY_TOKEN=... python remote_controller.py
#
# Lists the user's players and observes their now-playing / status / queue as
# events arrive. When it first sees a device it makes that device primary and
# pauses it, to show a control round-trip. Run remote_player.py in another
# terminal (with the same token) to see both sides talk. Handlers run on a
# background poll thread — register them with .on(event, fn) and call .listen().
import os
import time

from rocksky import RemoteController


def main() -> None:
    token = os.environ.get("ROCKSKY_TOKEN")
    if not token:
        raise SystemExit("ROCKSKY_TOKEN is not set — export a Rocksky access token first.")

    controller = RemoteController(token, "Demo Controller")

    # Drive the first device we see exactly once: make it primary, then pause it.
    controlled: set[str] = set()

    def on_devices(e: object) -> None:
        print(f"[controller] {len(e.devices)} device(s), primary={e.primary_device}")
        for device in e.devices:
            if device.device_id in controlled:
                continue
            controlled.add(device.device_id)
            print(f"[controller] -> set_primary + pause {device.name} ({device.device_id})")
            controller.set_primary(device.device_id)
            controller.pause(device.device_id)

    controller.on("devices", on_devices)
    controller.on("now_playing", lambda e: print(f"[controller] {e.device_name}: {e.track.artist} — {e.track.title}"))
    controller.on("status", lambda e: print(f"[controller] {e.device_name}: {e.status}"))
    controller.on("queue", lambda e: print(f"[controller] {e.device_name}: queue index {e.index}"))
    controller.listen()

    print("watching devices for 60s (Ctrl-C to stop)…")
    try:
        time.sleep(60)
    except KeyboardInterrupt:
        pass
    finally:
        controller.disconnect()


if __name__ == "__main__":
    main()
