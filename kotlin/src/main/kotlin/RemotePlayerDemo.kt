// Rocksky Kotlin SDK demo — a remote *player*: expose this process as a
// controllable device that advertises a now-playing track and reacts to
// commands from any controller (e.g. the Rocksky miniplayer).
//
//   ROCKSKY_TOKEN=... gradle runRemotePlayer
//   ROCKSKY_TOKEN=... gradle run -PmainClass=RemotePlayerDemoKt
//
// Needs a real Rocksky access token in ROCKSKY_TOKEN.
import app.rocksky.RemoteNowPlaying
import app.rocksky.RemoteQueueItem
import app.rocksky.RemoteStatus
import app.rocksky.listen
import app.rocksky.remotePlayer

fun main() {
    val token = System.getenv("ROCKSKY_TOKEN")
    if (token.isNullOrBlank()) {
        System.err.println("ROCKSKY_TOKEN is required — set it to a Rocksky access token and re-run.")
        kotlin.system.exitProcess(1)
    }

    // Register this process as a controllable device.
    val player = remotePlayer(token, "Demo Player")

    // Dispatch incoming controller commands on a background daemon thread.
    player.listen {
        onPlay = { println("[player] play") }
        onPause = { println("[player] pause") }
        onNext = { println("[player] next") }
        onPrevious = { println("[player] previous") }
        onSeek = { ms -> println("[player] seek -> ${ms}ms") }
        onQueueJump = { i -> println("[player] queue jump -> $i") }
        onQueueRemove = { i -> println("[player] queue remove -> $i") }
        onEnqueue = { cmd -> println("[player] enqueue ${cmd.tracks.size} track(s), mode=${cmd.mode}") }
    }

    // Advertise a now-playing track + queue so controllers have something to show.
    player.setNowPlaying(
        RemoteNowPlaying(
            title = "Chaser",
            artist = "Calibro 35",
            album = "Jazzploitation",
            albumArtist = "Calibro 35",
            albumArt = "",
            durationMs = 182320uL,
            elapsedMs = 0uL,
            isPlaying = true,
        ),
    )
    player.setStatus(RemoteStatus.PLAYING)
    player.setQueue(
        listOf(
            RemoteQueueItem(
                uploadId = "",
                trackId = "",
                title = "Chaser",
                artist = "Calibro 35",
                album = "Jazzploitation",
                albumArtist = "Calibro 35",
                albumArt = "",
                durationMs = 182320uL,
                songUri = "",
                albumUri = "",
                trackNumber = 0,
            ),
        ),
        0u,
    )

    println("advertising \"Chaser\" — control this player from the Rocksky miniplayer for 30s…")
    Thread.sleep(30_000)

    player.disconnect()
}
