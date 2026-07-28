// Rocksky Gleam SDK demo — a controllable remote player.
//
// Registers as a device, advertises a now-playing track, and prints every
// command a controller sends (play / pause / next / previous / seek / queue /
// enqueue). Uses the SDK's blocking poll loop: call `next_command` until it
// returns `Ok(None)` (disconnected).
//
// Requires a Rocksky access token in the ROCKSKY_TOKEN env var.
//   ROCKSKY_TOKEN=... gleam run -m remote_player
import envoy
import gleam/io
import gleam/option.{Some}
import gleam/string
import rocksky/remote_player.{NowPlaying, QueueItem}

pub fn main() {
  case envoy.get("ROCKSKY_TOKEN") {
    Error(_) -> {
      io.println("ROCKSKY_TOKEN is not set. Export a Rocksky access token:")
      io.println("  ROCKSKY_TOKEN=... gleam run -m remote_player")
    }
    Ok(token) -> run(token)
  }
}

fn run(token: String) -> Nil {
  // Register a controllable player in the background.
  let player = remote_player.connect(token, "Demo Player")
  let _ = remote_player.set_status(player, remote_player.Playing)

  // Advertise a hard-coded now-playing track.
  let _ =
    remote_player.set_now_playing(
      player,
      NowPlaying(
        title: "Chaser",
        artist: "Calibro 35",
        album: "Jazzploitation",
        album_artist: "Calibro 35",
        album_art: "",
        duration_ms: 214_000,
        elapsed_ms: 0,
        is_playing: True,
      ),
    )

  // Advertise a one-track queue with the first item active.
  let _ =
    remote_player.set_queue(
      player,
      [
        QueueItem(
          upload_id: "",
          track_id: "",
          title: "Chaser",
          artist: "Calibro 35",
          album: "Jazzploitation",
          album_artist: "Calibro 35",
          album_art: "",
          duration_ms: 214_000,
          song_uri: "",
          album_uri: "",
          track_number: 1,
        ),
      ],
      0,
    )

  io.println("Demo Player connected — waiting for commands...")
  // Drain commands on a background process in a real app; shown inline here.
  player_loop(player)
}

fn player_loop(player: remote_player.RemotePlayer) -> Nil {
  case remote_player.next_command(player) {
    Ok(Some(command)) -> {
      case command {
        remote_player.Play -> io.println("-> play")
        remote_player.Pause -> io.println("-> pause")
        remote_player.Next -> io.println("-> next")
        remote_player.Previous -> io.println("-> previous")
        remote_player.Seek(ms) -> io.println("-> seek " <> string.inspect(ms))
        remote_player.QueueJump(i) ->
          io.println("-> queue_jump " <> string.inspect(i))
        remote_player.QueueRemove(i) ->
          io.println("-> queue_remove " <> string.inspect(i))
        remote_player.Enqueue(tracks, mode, _, _) ->
          io.println("-> enqueue " <> string.inspect(tracks) <> " mode=" <> mode)
      }
      player_loop(player)
    }
    // None => disconnected; any decode/core error also ends the loop here.
    _ -> io.println("player disconnected")
  }
}
