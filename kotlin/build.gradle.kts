plugins {
    kotlin("jvm") version "2.0.21"
    application
}
repositories { mavenCentral() }
dependencies { implementation("app.rocksky:rocksky-kotlin:0.7.0") }
application { mainClass.set("DemoKt") }
tasks.named<JavaExec>("run") { jvmArgs("--enable-native-access=ALL-UNNAMED") }
