# Rocksky Python SDK demo — a tour of the AppView read queries (no auth).
import json

from rocksky import AppView, DateInterval, song_hash

# A sample actor with plenty of history.
ACTOR = "did:plc:7vdlgi2bflelz7mmuxoqjfcr"

av = AppView()  # defaults to https://api.rocksky.app

# Platform totals.
s = av.global_stats()
print(f"global: {s.scrobbles} scrobbles · {s.users} users · {s.tracks} tracks")

# Charts over a typed date window — this past week.
print("\ntop tracks this week:")
for t in av.top_tracks_interval(5, 0, DateInterval.LAST_DAYS(days=7)):
    print(f"  {t.artist} — {t.title}")

# Top artists, all-time.
print("\ntop artists (all-time):")
for a in av.top_artists(5, 0):
    print(f"  {a.name} · {a.play_count or 0} plays")

# Catalog + drill down into one album's tracklist.
albums = av.catalog_albums(3, 0, None)
print("\nalbums:")
for al in albums:
    print(f"  {al.artist} — {al.title}")
if albums and albums[0].uri:
    print(f'tracks on "{albums[0].title}":')
    for t in av.album_tracks(albums[0].uri):
        print(f"  {t.track_number or 0}. {t.title}")

# Match a bare title + artist to full canonical metadata (a JSON string).
mm = json.loads(av.match_song("Chaser", "Calibro 35", None, None))
print(f'\nmatch "Chaser" / Calibro 35 -> {mm["album"]} · {mm["duration"]}ms · mbId {mm["mbId"]}')

# An actor: profile, loved songs, and social graph.
profile = av.profile(ACTOR)
print(f"\nactor: {profile.handle or ACTOR}")

# Totals come from stats; loved_songs returns a page (here, a 3-item sample).
stats = json.loads(av.get("app.rocksky.stats.getStats", {"did": ACTOR}))
loved = av.loved_songs(ACTOR, 3, 0)
print(f"  loved songs: {stats['lovedTracks']} (showing {len(loved)})")
print(f"  follows: {len(av.follows(ACTOR, 100, None))} · followers: {len(av.followers(ACTOR, 100, None))}")

# Universal escape hatch — any read query by nsid returns raw JSON (a string).
print("\nget() escape hatch — stats keys:", list(stats.keys()))

# Identity hash — identical across every Rocksky SDK.
print("\nsong hash:", song_hash("Chaser", "Calibro 35", "Jazzploitation"))
