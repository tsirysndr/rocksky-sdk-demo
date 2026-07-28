// Rocksky remote controller demo — a remote UI.
//   ROCKSKY_TOKEN=<jwt> bun run remote-controller.ts
//
// Connects over the WebSocket and prints device snapshots, now-playing, status,
// and primary-device events as they arrive. As a demo, it makes the first device
// it sees primary and pauses it.
import { RemoteController } from "@rocksky/sdk/remote";

const token = process.env.ROCKSKY_TOKEN;
if (!token) {
  console.error("ROCKSKY_TOKEN is required — set it to a Rocksky access token.");
  process.exit(1);
}

const controller = new RemoteController({ token, name: "Demo Controller" });
controller
  .on("devices", ({ primaryDevice, devices }) => {
    console.log(`devices: ${devices.length} (primary ${primaryDevice ?? "none"})`);
    for (const d of devices) {
      const np = d.nowPlaying ? `${d.nowPlaying.artist} — ${d.nowPlaying.title}` : "(idle)";
      console.log(`  · ${d.name} [${d.deviceId}] ${np}`);
    }
    // Make the first device primary and pause it, as a demo.
    if (devices[0]) {
      controller.setPrimary(devices[0].deviceId);
      controller.pause(devices[0].deviceId);
    }
  })
  .on("nowPlaying", ({ deviceName, track }) =>
    console.log(`♪ ${deviceName}: ${track.artist} — ${track.title}`),
  )
  .on("status", ({ deviceName, status }) => console.log(`● ${deviceName}: ${status}`))
  .on("primaryChanged", ({ deviceId }) => console.log(`★ primary → ${deviceId}`));
controller.connect();

console.log("controller connected — listening (Ctrl-C to quit)…");
