# Rocksky Ruby SDK demo — a tour of the AppView read queries (no auth).
require "rocksky"

# A sample actor with plenty of history.
ACTOR = "did:plc:7vdlgi2bflelz7mmuxoqjfcr"

# Platform totals.
stats = Rocksky.global_stats
puts "global: #{stats["scrobbles"]} scrobbles · #{stats["users"]} users · #{stats["tracks"]} tracks"

# Charts over a typed date window — this past week.
puts "\ntop tracks this week:"
Rocksky.top_tracks_interval(limit: 5, interval: [:days, 7]).each do |t|
  puts "  #{t["artist"]} — #{t["title"]}"
end

# Top artists, all-time.
puts "\ntop artists (all-time):"
Rocksky.top_artists_interval(limit: 5, interval: :all).each do |a|
  puts "  #{a["name"]} · #{a["playCount"]} plays"
end

# The whole read-query catalog is reachable via get(nsid, params).
albums = Rocksky.get("app.rocksky.album.getAlbums", { limit: 3 })["albums"]
puts "\nalbums:"
albums.each { |al| puts "  #{al["artist"]} — #{al["title"]}" }
if (uri = albums.first && albums.first["uri"])
  puts "tracks on \"#{albums.first["title"]}\":"
  Rocksky.get("app.rocksky.album.getAlbumTracks", { uri: uri })["tracks"].each do |t|
    puts "  #{t["trackNumber"]}. #{t["title"]}"
  end
end

# Match a bare title + artist to full canonical metadata.
mm = Rocksky.match_song("Chaser", "Calibro 35")
puts "\nmatch \"Chaser\" / Calibro 35 -> #{mm["album"]} · #{mm["duration"]}ms · mbId #{mm["mbId"]}"

# An actor: profile, loved songs, and social graph — all via get / named reads.
# Totals come from stats; getActorLovedSongs returns a page (here, a 3-item sample).
profile = Rocksky.profile(ACTOR)
stats = Rocksky.get("app.rocksky.stats.getStats", { did: ACTOR })
loved = Rocksky.get("app.rocksky.actor.getActorLovedSongs", { did: ACTOR, limit: 3 })["tracks"]
follows = Rocksky.get("app.rocksky.graph.getFollows", { actor: ACTOR, limit: 100 })["follows"]
puts "\nactor: #{profile["handle"] || ACTOR}"
puts "  loved songs: #{stats["lovedTracks"]} (showing #{loved.length})"
puts "  follows: #{follows.length}"

# Identity hash — identical across every Rocksky SDK.
puts "\nsong hash: #{Rocksky.song_hash("Chaser", "Calibro 35", "Jazzploitation")}"
