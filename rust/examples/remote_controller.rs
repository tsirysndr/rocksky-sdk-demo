// Rocksky Rust SDK demo — a remote controller (a remote UI).
//
// Lists your devices and their now-playing / status / queue as events arrive,
// then makes the first device it sees primary and pauses it.
//
//   ROCKSKY_TOKEN=<jwt> cargo run --example remote_controller
use std::env;
use std::process;

use rocksky_sdk::{RemoteController, RemoteControllerConfig, RemoteEvent};

#[tokio::main]
async fn main() {
    let token = match env::var("ROCKSKY_TOKEN") {
        Ok(t) if !t.is_empty() => t,
        _ => {
            eprintln!("ROCKSKY_TOKEN is required — set it to a Rocksky access token.");
            process::exit(1);
        }
    };

    let controller =
        RemoteController::connect(RemoteControllerConfig::new(token, "Demo Controller"));

    println!("controller connected — listening for devices (Ctrl-C to quit)…");
    while let Some(event) = controller.next_event().await {
        match event {
            RemoteEvent::Devices { devices, .. } => {
                println!("devices: {}", devices.len());
                for d in &devices {
                    let np = d
                        .now_playing
                        .as_ref()
                        .map(|t| format!("{} — {}", t.artist, t.title))
                        .unwrap_or_else(|| "(idle)".into());
                    println!("  · {} [{}] {np}", d.name, d.device_id);
                }
                // Make the first device primary and pause it, as a demo.
                if let Some(first) = devices.first() {
                    controller.set_primary(first.device_id.clone());
                    controller.pause(Some(first.device_id.clone()));
                }
            }
            RemoteEvent::NowPlaying {
                device_name, track, ..
            } => println!("♪ {device_name}: {} — {}", track.artist, track.title),
            RemoteEvent::Status {
                device_name,
                status,
                ..
            } => println!("● {device_name}: {status:?}"),
            RemoteEvent::PrimaryChanged { device_id } => println!("★ primary → {device_id}"),
            RemoteEvent::DeviceRegistered { name, .. } => println!("+ device {name}"),
            RemoteEvent::DeviceUnregistered { device_id } => println!("- device {device_id}"),
            RemoteEvent::Queue {
                device_name, queue, ..
            } => println!("≡ {device_name}: {} in queue", queue.len()),
        }
    }
}
