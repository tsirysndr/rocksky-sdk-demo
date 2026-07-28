// Remote player — a Rocksky-controllable device.
//
// It registers as a device, advertises a now-playing track, and prints every
// command a controller sends (play / pause / next / previous / seek / enqueue …).
//
//	ROCKSKY_TOKEN=<jwt> go run ./remoteplayer
package main

import (
	"context"
	"fmt"
	"os"
	"os/signal"

	"github.com/tsirysndr/rocksky/sdk/go/rocksky"
)

func main() {
	token := os.Getenv("ROCKSKY_TOKEN")
	if token == "" {
		fmt.Fprintln(os.Stderr, "error: set ROCKSKY_TOKEN to a Rocksky access token")
		os.Exit(1)
	}

	ctx, stop := signal.NotifyContext(context.Background(), os.Interrupt)
	defer stop()

	p := rocksky.NewRemotePlayer(rocksky.RemotePlayerOptions{
		Token: token,
		Name:  "Demo Player",
		Handlers: rocksky.RemotePlayerHandlers{
			Play:     func() { fmt.Println("▶ play") },
			Pause:    func() { fmt.Println("⏸ pause") },
			Next:     func() { fmt.Println("⏭ next") },
			Previous: func() { fmt.Println("⏮ previous") },
			Seek:     func(ms int64) { fmt.Printf("⏩ seek %dms\n", ms) },
			Enqueue: func(cmd rocksky.EnqueueCommand) {
				fmt.Printf("+ enqueue %d track(s) (%s)\n", len(cmd.Tracks), cmd.Mode)
			},
		},
	})
	go p.Run(ctx)

	// Advertise a hard-coded now-playing track + transport status.
	p.SetNowPlaying(rocksky.RemoteNowPlaying{
		Title: "Chaser", Artist: "Calibro 35", Album: "Jazzploitation",
		DurationMs: 182320, IsPlaying: true,
	})
	p.SetStatus("playing")

	fmt.Println("player connected — waiting for commands (Ctrl-C to quit)…")
	<-ctx.Done()
}
