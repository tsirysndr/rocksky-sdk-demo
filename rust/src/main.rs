// Rocksky Rust SDK demo — a tour of the AppView read queries (no auth).
use rocksky_sdk::dedup::song_hash;
use rocksky_sdk::{AppView, DateInterval};

// A sample actor with plenty of history.
const ACTOR: &str = "did:plc:7vdlgi2bflelz7mmuxoqjfcr";

#[tokio::main]
async fn main() -> rocksky_sdk::Result<()> {
    let av = AppView::new(rocksky_sdk::DEFAULT_APPVIEW);

    // Platform totals.
    let s = av.global_stats().await?;
    println!("global: {} scrobbles · {} users · {} tracks", s.scrobbles, s.users, s.tracks);

    // Charts over a typed date window — this past week.
    println!("\ntop tracks this week:");
    for t in av.top_tracks_interval(5, 0, DateInterval::LastDays(7)).await? {
        println!("  {} — {}", t.artist.as_deref().unwrap_or("?"), t.title.as_deref().unwrap_or("?"));
    }

    // Top artists, all-time.
    println!("\ntop artists (all-time):");
    for a in av.top_artists(5, 0).await? {
        println!("  {} · {} plays", a.name.as_deref().unwrap_or("?"), a.play_count.unwrap_or(0));
    }

    // Catalog + drill down into one album's tracklist.
    let albums = av.catalog_albums(3, 0, None).await?;
    println!("\nalbums:");
    for al in &albums {
        println!("  {} — {}", al.artist.as_deref().unwrap_or("?"), al.title.as_deref().unwrap_or("?"));
    }
    if let Some(uri) = albums.first().and_then(|a| a.uri.clone()) {
        println!("tracks on \"{}\":", albums[0].title.as_deref().unwrap_or("?"));
        for t in av.album_tracks(&uri).await? {
            println!("  {}. {}", t.track_number.unwrap_or(0), t.title.as_deref().unwrap_or("?"));
        }
    }

    // Match a bare title + artist to full canonical metadata (what the
    // match-scrobble path uses under the hood).
    let m = av.match_song("Chaser", "Calibro 35", None, None).await?;
    println!(
        "\nmatch \"Chaser\" / Calibro 35 -> {} · {}ms · mbId {}",
        m.get("album").and_then(|v| v.as_str()).unwrap_or("?"),
        m.get("duration").and_then(|v| v.as_i64()).unwrap_or(0),
        m.get("mbId").and_then(|v| v.as_str()).unwrap_or("?"),
    );

    // An actor: profile, their loved songs, and their social graph.
    let profile = av.profile(ACTOR).await?;
    println!("\nactor: {}", profile.handle.as_deref().unwrap_or(ACTOR));

    // Totals come from stats; loved_songs returns a page (here, a 3-item sample).
    let stats = av.get("app.rocksky.stats.getStats", &[("did".into(), ACTOR.into())]).await?;
    let loved = av.loved_songs(ACTOR, 3, 0).await?;
    println!("  loved songs: {} (showing {})", stats["lovedTracks"], loved.len());
    println!("  follows: {} · followers: {}",
        av.follows(ACTOR, 100, None).await?.len(),
        av.followers(ACTOR, 100, None).await?.len());

    // Universal escape hatch — any read query by nsid returns raw JSON.
    println!("\nget() escape hatch — stats keys: {:?}",
        stats.as_object().map(|o| o.keys().cloned().collect::<Vec<_>>()));

    // Identity hash — identical across every Rocksky SDK.
    println!("\nsong hash: {}", song_hash("Chaser", "Calibro 35", "Jazzploitation"));
    Ok(())
}
