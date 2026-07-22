// Rocksky Gleam SDK demo — a tour of the AppView read queries (no auth).
import gleam/io
import gleam/string
import rocksky/client

const actor = "did:plc:7vdlgi2bflelz7mmuxoqjfcr"

pub fn main() {
  // Platform totals.
  io.println("global stats: " <> string.inspect(client.global_stats()))

  // Charts over a typed date window — this past week (Dynamic {ok, tracks}).
  io.println(
    "top tracks this week: "
    <> string.inspect(client.top_tracks_interval(5, 0, client.LastDays(7))),
  )

  // Top artists, all-time.
  io.println(
    "top artists: "
    <> string.inspect(client.top_artists_interval(5, 0, client.AllTime)),
  )

  // The whole read-query catalog is reachable via get(nsid, params_json).
  io.println(
    "albums: "
    <> string.inspect(client.get("app.rocksky.album.getAlbums", "{\"limit\":3}")),
  )

  // An actor's follow graph, via get.
  io.println(
    "follows: "
    <> string.inspect(client.get(
      "app.rocksky.graph.getFollows",
      "{\"actor\":\"" <> actor <> "\",\"limit\":100}",
    )),
  )

  // Match a bare title + artist to full canonical metadata.
  io.println(
    "match: " <> string.inspect(client.match_song("Chaser", "Calibro 35")),
  )

  // Identity hash — identical across every Rocksky SDK.
  io.println(
    "song hash: " <> client.song_hash("Chaser", "Calibro 35", "Jazzploitation"),
  )
}
