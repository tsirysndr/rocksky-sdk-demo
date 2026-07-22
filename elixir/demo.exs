# Rocksky Elixir SDK demo — a tour of the AppView read queries (no auth).
actor = "did:plc:7vdlgi2bflelz7mmuxoqjfcr"

# Platform totals.
{:ok, stats} = Rocksky.global_stats()
IO.puts("global: #{stats["scrobbles"]} scrobbles · #{stats["users"]} users · #{stats["tracks"]} tracks")

# Charts over a typed date window — this past week.
IO.puts("\ntop tracks this week:")
{:ok, top} = Rocksky.top_tracks_interval(5, 0, {:days, 7})
for t <- top, do: IO.puts("  #{t["artist"]} — #{t["title"]}")

# Top artists, all-time.
IO.puts("\ntop artists (all-time):")
{:ok, artists} = Rocksky.top_artists_interval(5, 0, :all)
for a <- artists, do: IO.puts("  #{a["name"]} · #{a["playCount"]} plays")

# The whole read-query catalog is reachable via get(nsid, params).
{:ok, %{"albums" => albums}} = Rocksky.get("app.rocksky.album.getAlbums", %{"limit" => 3})
IO.puts("\nalbums:")
for al <- albums, do: IO.puts("  #{al["artist"]} — #{al["title"]}")

case albums do
  [%{"uri" => uri, "title" => title} | _] ->
    IO.puts(~s(tracks on "#{title}":))
    {:ok, %{"tracks" => tracks}} = Rocksky.get("app.rocksky.album.getAlbumTracks", %{"uri" => uri})
    for t <- tracks, do: IO.puts("  #{t["trackNumber"]}. #{t["title"]}")

  _ ->
    :ok
end

# Match a bare title + artist to full canonical metadata.
{:ok, mm} = Rocksky.match_song("Chaser", "Calibro 35")
IO.puts(~s(\nmatch "Chaser" / Calibro 35 -> #{mm["album"]} · #{mm["duration"]}ms · mbId #{mm["mbId"]}))

# An actor: profile + social graph.
{:ok, profile} = Rocksky.profile(actor)
{:ok, %{"follows" => follows}} = Rocksky.get("app.rocksky.graph.getFollows", %{"actor" => actor, "limit" => 100})
IO.puts("\nactor: #{profile["handle"] || actor}")
IO.puts("  follows: #{length(follows)}")

# Identity hash — identical across every Rocksky SDK.
IO.puts("\nsong hash: #{Rocksky.song_hash("Chaser", "Calibro 35", "Jazzploitation")}")
