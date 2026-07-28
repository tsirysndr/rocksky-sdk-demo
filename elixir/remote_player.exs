# Rocksky Elixir SDK demo — a remote player.
#
# Registers a controllable device over the remote-control WebSocket, advertises
# a now-playing track, and prints every command a controller sends it.
#
#   ROCKSKY_TOKEN=<jwt> mix run remote_player.exs
#
# Needs a Rocksky access token (JWT) in $ROCKSKY_TOKEN.

token =
  case System.get_env("ROCKSKY_TOKEN") do
    nil ->
      IO.puts("set ROCKSKY_TOKEN to a Rocksky access token")
      System.halt(1)

    "" ->
      IO.puts("set ROCKSKY_TOKEN to a Rocksky access token")
      System.halt(1)

    t ->
      t
  end

# Register as a controllable device — this name shows up in the controller's
# device picker.
player = Rocksky.RemotePlayer.connect(token, "Demo Player")

# React to commands a controller sends us. Each handler just prints so it's
# visibly working; a real player would drive its playback engine here.
Rocksky.RemotePlayer.listen(player, %{
  play: fn -> IO.puts("player: play") end,
  pause: fn -> IO.puts("player: pause") end,
  next: fn -> IO.puts("player: next") end,
  previous: fn -> IO.puts("player: previous") end,
  seek: fn ms -> IO.puts("player: seek #{ms}ms") end,
  queue_jump: fn i -> IO.puts("player: queue jump -> #{i}") end,
  queue_remove: fn i -> IO.puts("player: queue remove #{i}") end,
  enqueue: fn cmd -> IO.puts("player: enqueue #{length(cmd["tracks"])} track(s)") end
})

# Advertise what we're "playing".
{:ok, _} =
  Rocksky.RemotePlayer.set_now_playing(player, %{
    "title" => "Chaser",
    "artist" => "Calibro 35",
    "album" => "Jazzploitation",
    "albumArtist" => "Calibro 35",
    "durationMs" => 182_320,
    "elapsedMs" => 0,
    "isPlaying" => true
  })

{:ok, _} = Rocksky.RemotePlayer.set_status(player, "playing")

{:ok, _} =
  Rocksky.RemotePlayer.set_queue(
    player,
    [%{"title" => "Chaser", "artist" => "Calibro 35", "durationMs" => 182_320}],
    0
  )

IO.puts("player: registered as \"Demo Player\", now playing \"Chaser\"")
IO.puts("listening for commands for 30s (drive it from remote_controller.exs)...")
Process.sleep(30_000)

Rocksky.RemotePlayer.disconnect(player)
IO.puts("done")
