plugins {
    kotlin("jvm") version "2.0.21"
    application
}
repositories { mavenCentral() }
dependencies { implementation("app.rocksky:rocksky-kotlin:0.10.0") }

// The read-only tour is the default. Override with -PmainClass=... to run any
// main (e.g. the remote demos below).
val entryPoint = (project.findProperty("mainClass") as String?) ?: "DemoKt"
application { mainClass.set(entryPoint) }
tasks.named<JavaExec>("run") { jvmArgs("--enable-native-access=ALL-UNNAMED") }

// Dedicated run tasks for the remote player / controller examples. Both need a
// ROCKSKY_TOKEN env var (the examples exit early if it is unset).
tasks.register<JavaExec>("runRemotePlayer") {
    group = "application"
    description = "Run the remote player example (needs ROCKSKY_TOKEN)."
    classpath = sourceSets["main"].runtimeClasspath
    mainClass.set("RemotePlayerDemoKt")
    jvmArgs("--enable-native-access=ALL-UNNAMED")
}
tasks.register<JavaExec>("runRemoteController") {
    group = "application"
    description = "Run the remote controller example (needs ROCKSKY_TOKEN)."
    classpath = sourceSets["main"].runtimeClasspath
    mainClass.set("RemoteControllerDemoKt")
    jvmArgs("--enable-native-access=ALL-UNNAMED")
}
