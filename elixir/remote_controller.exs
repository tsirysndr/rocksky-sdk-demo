# Rocksky Elixir SDK demo — a remote controller.
#
# Registers as a remote UI over the remote-control WebSocket, prints device /
# now-playing / status / queue events as they arrive, and drives the first
# device it sees: set_primary then pause.
#
#   ROCKSKY_TOKEN=<jwt> mix run remote_controller.exs
#
# Needs a Rocksky access token (JWT) in $ROCKSKY_TOKEN. Run remote_player.exs in
# another terminal (same account) to have a device to control.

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

ctl = Rocksky.RemoteController.connect(token, "Demo Controller")

# Remember the parent so the handlers (running in the listen task) can hand the
# first device id back for us to drive.
parent = self()

# Observe the user's devices and their playback state.
Rocksky.RemoteController.listen(ctl, %{
  devices: fn e ->
    devices = e["devices"] || []
    IO.puts("controller: #{length(devices)} device(s)")

    case devices do
      [%{"device_id" => id} = d | _] ->
        IO.puts("  first device: #{d["name"] || id} (#{id})")
        send(parent, {:device, id})

      _ ->
        :ok
    end
  end,
  device_registered: fn e -> IO.puts("controller: device registered #{e["deviceId"]}") end,
  primary_changed: fn e -> IO.puts("controller: primary is now #{e["deviceId"]}") end,
  now_playing: fn e -> IO.puts("controller: now playing on #{e["deviceId"]}") end,
  status: fn e -> IO.puts("controller: status #{e["status"]} on #{e["deviceId"]}") end,
  queue: fn e -> IO.puts("controller: queue update on #{e["deviceId"]}") end
})

IO.puts("controller: waiting for a device...")

# Drive the first device we see: make it primary, then pause it.
receive do
  {:device, id} ->
    IO.puts("controller: set_primary + pause -> #{id}")
    {:ok, _} = Rocksky.RemoteController.set_primary(ctl, id)
    {:ok, _} = Rocksky.RemoteController.pause(ctl, id)
after
  15_000 ->
    IO.puts("controller: no device seen (start remote_player.exs on the same account)")
end

IO.puts("listening for 10s...")
Process.sleep(10_000)

Rocksky.RemoteController.disconnect(ctl)
IO.puts("done")
