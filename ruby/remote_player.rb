# Rocksky Ruby SDK demo — a controllable remote player.
#
#   ROCKSKY_TOKEN=<access-token> ruby remote_player.rb
#
# Registers a device, advertises a now-playing track, and prints every command
# a controller sends (play / pause / next / previous / seek / enqueue / queue …).
require "rocksky"

token = ENV["ROCKSKY_TOKEN"]
abort "set ROCKSKY_TOKEN to a Rocksky access token first" if token.nil? || token.empty?

# --- Player: a controllable device -----------------------------------------
player = Rocksky::RemotePlayer.connect(token, "Demo Player")

player.on(:play)     { puts "▶  play" }
player.on(:pause)    { puts "⏸  pause" }
player.on(:next)     { puts "⏭  next" }
player.on(:previous) { puts "⏮  previous" }
player.on(:seek)     { |cmd| puts "⤢  seek to #{cmd[:position]}ms" }
player.on(:queue_jump)   { |cmd| puts "↦  jump to ##{cmd[:index]}" }
player.on(:queue_remove) { |cmd| puts "␡  remove ##{cmd[:index]}" }
player.on(:enqueue) do |cmd|
  puts "＋ enqueue #{cmd[:tracks]&.size} track(s) (mode=#{cmd[:mode]}, shuffle=#{cmd[:shuffle]})"
end
player.listen # background thread dispatching incoming commands

# Advertise what we're "playing".
player.set_now_playing(
  "title" => "Chaser", "artist" => "Calibro 35", "album" => "Jazzploitation",
  "albumArtist" => "Calibro 35", "durationMs" => 182_320, "elapsedMs" => 0,
  "isPlaying" => true
)
player.set_status("playing")
player.set_queue(
  [{ "title" => "Chaser", "artist" => "Calibro 35", "durationMs" => 182_320 }], 0
)

puts "player \"Demo Player\" connected — waiting for commands (Ctrl-C to stop)…"

# Keep the process alive so the background thread can dispatch commands.
trap("INT") { player.disconnect } # unblocks the sleep below
sleep
player.disconnect
player.close
