// Rocksky Rust SDK demo — a controllable remote player.
//
// Advertises a hard-coded now-playing track, then obeys commands from any
// controller or miniplayer over the WebSocket.
//
//   ROCKSKY_TOKEN=<jwt> cargo run --example remote_player
use std::env;
use std::process;

use rocksky_sdk::{
    RemoteCommand, RemoteNowPlaying, RemotePlayer, RemotePlayerConfig, RemoteStatus,
};

#[tokio::main]
async fn main() {
    let token = match env::var("ROCKSKY_TOKEN") {
        Ok(t) if !t.is_empty() => t,
        _ => {
            eprintln!("ROCKSKY_TOKEN is required — set it to a Rocksky access token.");
            process::exit(1);
        }
    };

    let player = RemotePlayer::connect(RemotePlayerConfig::new(token, "Demo Player"));

    // Advertise something to play.
    player.set_now_playing(RemoteNowPlaying {
        title: "Chaser".into(),
        artist: "Calibro 35".into(),
        album: "Jazzploitation".into(),
        duration_ms: 182_320,
        is_playing: true,
        ..Default::default()
    });
    player.set_status(RemoteStatus::Playing);

    println!("player connected — waiting for commands (Ctrl-C to quit)…");
    while let Some(cmd) = player.next_command().await {
        match cmd {
            RemoteCommand::Play => {
                println!("▶ play");
                player.set_status(RemoteStatus::Playing);
            }
            RemoteCommand::Pause => {
                println!("⏸ pause");
                player.set_status(RemoteStatus::Paused);
            }
            RemoteCommand::Next => println!("⏭ next"),
            RemoteCommand::Previous => println!("⏮ previous"),
            RemoteCommand::Seek { position_ms } => println!("⏩ seek {position_ms}ms"),
            RemoteCommand::QueueJump { index } => println!("↦ jump to {index}"),
            RemoteCommand::QueueRemove { index } => println!("✕ remove {index}"),
            RemoteCommand::Enqueue { tracks, mode, .. } => {
                println!("+ enqueue {} track(s) ({mode})", tracks.len())
            }
        }
    }
}
