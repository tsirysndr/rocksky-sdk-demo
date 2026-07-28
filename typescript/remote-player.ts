// Rocksky remote player demo — a controllable device.
//   ROCKSKY_TOKEN=<jwt> bun run remote-player.ts
//
// Connects over the WebSocket, advertises a now-playing track, and prints every
// command a controller sends (play / pause / next / previous / seek / enqueue).
import { RemotePlayer } from "@rocksky/sdk/remote";

const token = process.env.ROCKSKY_TOKEN;
if (!token) {
  console.error("ROCKSKY_TOKEN is required — set it to a Rocksky access token.");
  process.exit(1);
}

const player = new RemotePlayer({ token, name: "Demo Player" });
player
  .on("play", () => console.log("▶ play"))
  .on("pause", () => console.log("⏸ pause"))
  .on("next", () => console.log("⏭ next"))
  .on("previous", () => console.log("⏮ previous"))
  .on("seek", (ms) => console.log(`⏩ seek ${ms}ms`))
  .on("enqueue", (cmd) => console.log(`+ enqueue ${cmd.tracks.length} track(s) (${cmd.mode})`));
player.connect();

// Advertise a now-playing track so controllers have something to see.
player.setNowPlaying({
  title: "Chaser",
  artist: "Calibro 35",
  album: "Jazzploitation",
  durationMs: 182320,
  isPlaying: true,
});
player.setStatus("playing");

console.log("player connected — waiting for commands (Ctrl-C to quit)…");
