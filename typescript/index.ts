// Rocksky TypeScript SDK demo — a tour of the AppView read queries (no auth).
import { RockskyClient, Interval, songHash } from "@rocksky/sdk";

// A sample actor with plenty of history.
const ACTOR = "did:plc:7vdlgi2bflelz7mmuxoqjfcr";

const rk = new RockskyClient();

// Platform totals.
const s = await rk.globalStats();
console.log(`global: ${s.scrobbles} scrobbles · ${s.users} users · ${s.tracks} tracks`);

// Charts over a typed date window — this past week.
console.log("\ntop tracks this week:");
for (const t of await rk.topTracksInterval(5, 0, Interval.lastDays(7))) {
  console.log(`  ${t.artist} — ${t.title}`);
}

// Top artists, all-time.
console.log("\ntop artists (all-time):");
for (const a of await rk.topArtists(5, 0)) {
  console.log(`  ${a.name} · ${a.playCount ?? 0} plays`);
}

// Catalog + drill down into one album's tracklist.
const albums = await rk.catalogAlbums(3, 0);
console.log("\nalbums:");
for (const al of albums) console.log(`  ${al.artist} — ${al.title}`);
if (albums[0]?.uri) {
  console.log(`tracks on "${albums[0].title}":`);
  for (const t of await rk.albumTracks(albums[0].uri)) {
    console.log(`  ${t.trackNumber ?? 0}. ${t.title}`);
  }
}

// Match a bare title + artist to full canonical metadata (what match-scrobble uses).
const mm = (await rk.matchSong("Chaser", "Calibro 35")) as Record<string, unknown>;
console.log(`\nmatch "Chaser" / Calibro 35 -> ${mm.album} · ${mm.duration}ms · mbId ${mm.mbId}`);

// An actor: profile, loved songs, and social graph.
const profile = await rk.profile(ACTOR);
console.log(`\nactor: ${profile.handle ?? ACTOR}`);

// Totals come from stats; lovedSongs returns a page (here, a 3-item sample).
const stats = (await rk.get("app.rocksky.stats.getStats", { did: ACTOR })) as Record<string, unknown>;
const loved = await rk.lovedSongs(ACTOR, 3, 0);
console.log(`  loved songs: ${stats.lovedTracks} (showing ${loved.length})`);
console.log(
  `  follows: ${(await rk.follows(ACTOR, 100)).length} · followers: ${(await rk.followers(ACTOR, 100)).length}`,
);

// Universal escape hatch — any read query by nsid returns raw JSON.
console.log("\nget() escape hatch — stats keys:", Object.keys(stats));

// Identity hash — identical across every Rocksky SDK.
console.log("\nsong hash:", songHash("Chaser", "Calibro 35", "Jazzploitation"));
