// Rocksky Kotlin SDK demo — a remote *controller*: a remote UI that observes
// the user's players and drives them (play / pause / seek / …).
//
//   ROCKSKY_TOKEN=... gradle runRemoteController
//   ROCKSKY_TOKEN=... gradle run -PmainClass=RemoteControllerDemoKt
//
// Needs a real Rocksky access token in ROCKSKY_TOKEN. Run the player demo (or the
// Rocksky miniplayer) alongside it to see devices show up.
import app.rocksky.listen
import app.rocksky.remoteController
import java.util.concurrent.atomic.AtomicBoolean

fun main() {
    val token = System.getenv("ROCKSKY_TOKEN")
    if (token.isNullOrBlank()) {
        System.err.println("ROCKSKY_TOKEN is required — set it to a Rocksky access token and re-run.")
        kotlin.system.exitProcess(1)
    }

    val controller = remoteController(token, "Demo Controller")

    // On the first device we see, make it primary then pause it — then just
    // print every snapshot / now-playing / status / queue event as it arrives.
    val drove = AtomicBoolean(false)
    controller.listen {
        onDevices = { e ->
            println("[controller] ${e.devices.size} device(s), primary=${e.primaryDevice}")
            val first = e.devices.firstOrNull()
            if (first != null && drove.compareAndSet(false, true)) {
                println("[controller] set_primary + pause on \"${first.name}\" (${first.deviceId})")
                controller.setPrimary(first.deviceId)
                controller.pause(first.deviceId)
            }
        }
        onDeviceRegistered = { e -> println("[controller] device registered: ${e.name} (${e.deviceId})") }
        onDeviceUnregistered = { e -> println("[controller] device unregistered: ${e.deviceId}") }
        onPrimaryChanged = { e -> println("[controller] primary changed -> ${e.deviceId}") }
        onNowPlaying = { e -> println("[controller] ${e.deviceName}: ${e.track.artist} — ${e.track.title}") }
        onStatus = { e -> println("[controller] ${e.deviceName}: ${e.status}") }
        onQueue = { e -> println("[controller] ${e.deviceName}: queue index ${e.index} (${e.queue.size} item(s))") }
    }

    println("observing players for 30s — start the player demo or the Rocksky miniplayer…")
    Thread.sleep(30_000)

    controller.disconnect()
}
