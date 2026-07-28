// Rocksky Gleam SDK demo — a remote controller (remote UI).
//
// Observes the user's devices (snapshot / now-playing / status / queue events)
// and drives them. On the first device it sees, it makes it primary and pauses
// it. Uses the SDK's blocking poll loop: call `next_event` until it returns
// `Ok(None)` (disconnected).
//
// Requires a Rocksky access token in the ROCKSKY_TOKEN env var.
//   ROCKSKY_TOKEN=... gleam run -m remote_controller
import envoy
import gleam/io
import gleam/option.{type Option, None, Some}
import gleam/string
import rocksky/remote_controller

pub fn main() {
  case envoy.get("ROCKSKY_TOKEN") {
    Error(_) -> {
      io.println("ROCKSKY_TOKEN is not set. Export a Rocksky access token:")
      io.println("  ROCKSKY_TOKEN=... gleam run -m remote_controller")
    }
    Ok(token) -> run(token)
  }
}

fn run(token: String) -> Nil {
  let controller = remote_controller.connect(token, "Demo Controller")
  io.println("Demo Controller connected — observing devices...")
  // Observe devices, and drive the first one we see.
  controller_loop(controller, False)
}

fn controller_loop(
  controller: remote_controller.RemoteController,
  drove: Bool,
) -> Nil {
  case remote_controller.next_event(controller) {
    Ok(Some(event)) -> {
      let drove = case event {
        remote_controller.Devices(primary, devices) -> {
          io.println(
            "devices: "
            <> string.inspect(devices)
            <> " primary="
            <> describe_primary(primary),
          )
          // On the first device seen: make it primary, then pause it.
          case drove, devices {
            False, [device, ..] -> {
              io.println("driving " <> device.device_id <> ": set_primary + pause")
              let _ =
                remote_controller.set_primary(controller, device.device_id)
              let _ =
                remote_controller.pause(controller, Some(device.device_id))
              True
            }
            _, _ -> drove
          }
        }
        remote_controller.NowPlayingEvent(id, _, track) -> {
          io.println("now playing on " <> id <> ": " <> track.title)
          drove
        }
        remote_controller.StatusEvent(id, _, status) -> {
          io.println("status on " <> id <> ": " <> string.inspect(status))
          drove
        }
        other -> {
          io.println(string.inspect(other))
          drove
        }
      }
      controller_loop(controller, drove)
    }
    // None => disconnected; any decode/core error also ends the loop here.
    _ -> io.println("controller disconnected")
  }
}

fn describe_primary(primary: Option(String)) -> String {
  case primary {
    Some(id) -> id
    None -> "(none)"
  }
}
