// Rocksky Kotlin SDK demo — a tour of the AppView read queries (no auth).
import app.rocksky.AppView
// The real enum, not the `app.rocksky.DateInterval` typealias: Kotlin can't
// resolve a nested variant (`.LastDays`) through a typealias (KT-11968).
import uniffi.rocksky_uniffi.DateInterval
import app.rocksky.songHash

// A sample actor with plenty of history.
const val ACTOR = "did:plc:7vdlgi2bflelz7mmuxoqjfcr"

fun main() {
    val av = AppView()

    // Platform totals.
    val s = av.globalStats()
    println("global: ${s.scrobbles} scrobbles · ${s.users} users · ${s.tracks} tracks")

    // Charts over a typed date window — this past week.
    println("\ntop tracks this week:")
    av.topTracksInterval(5u, 0u, DateInterval.LastDays(7u)).forEach {
        println("  ${it.artist} — ${it.title}")
    }

    // Top artists, all-time.
    println("\ntop artists (all-time):")
    av.topArtists(5u, 0u).forEach { println("  ${it.name} · ${it.playCount ?: 0u} plays") }

    // Catalog + drill down into one album's tracklist.
    val albums = av.catalogAlbums(3u, 0u, null)
    println("\nalbums:")
    albums.forEach { println("  ${it.artist} — ${it.title}") }
    albums.firstOrNull()?.uri?.let { uri ->
        println("tracks on \"${albums[0].title}\":")
        av.albumTracks(uri).forEach { println("  ${it.trackNumber ?: 0u}. ${it.title}") }
    }

    // Match a bare title + artist to full canonical metadata (a JSON string).
    println("\nmatch \"Chaser\" / Calibro 35 -> ${av.matchSong("Chaser", "Calibro 35", null, null).take(80)}…")

    // An actor: profile, loved songs, and social graph.
    val profile = av.profile(ACTOR)
    println("\nactor: ${profile.handle ?: ACTOR}")

    // Totals come from stats; lovedSongs returns a page (here, a 3-item sample).
    val stats = av.get("app.rocksky.stats.getStats", mapOf("did" to ACTOR))
    val lovedTotal = Regex("\"lovedTracks\":(\\d+)").find(stats)?.groupValues?.get(1) ?: "?"
    val loved = av.lovedSongs(ACTOR, 3u, 0u)
    println("  loved songs: $lovedTotal (showing ${loved.size})")
    println("  follows: ${av.follows(ACTOR, 100u, null).size} · followers: ${av.followers(ACTOR, 100u, null).size}")

    // Universal escape hatch — any read query by nsid returns raw JSON (a string).
    println("\nget() escape hatch — stats json: ${stats.take(60)}…")

    // Identity hash — identical across every Rocksky SDK.
    println("\nsong hash: " + songHash("Chaser", "Calibro 35", "Jazzploitation"))
}
