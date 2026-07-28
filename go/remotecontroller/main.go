// Remote controller — a Rocksky remote UI.
//
// It lists the user's players and prints device snapshots, now-playing, status,
// and primary-device changes as they arrive. As a demo, it makes the first
// device it sees primary and pauses it.
//
//	ROCKSKY_TOKEN=<jwt> go run ./remotecontroller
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

	// Declared first so the handlers can close over it (they run after connect).
	var c *rocksky.RemoteController
	c = rocksky.NewRemoteController(rocksky.RemoteControllerOptions{
		Token: token,
		Name:  "Demo Controller",
		Handlers: rocksky.RemoteControllerHandlers{
			Devices: func(primary string, devices []rocksky.RemoteDevice) {
				fmt.Printf("devices: %d (primary %q)\n", len(devices), primary)
				for _, d := range devices {
					np := "(idle)"
					if d.NowPlaying != nil {
						np = fmt.Sprintf("%s — %s", d.NowPlaying.Artist, d.NowPlaying.Title)
					}
					fmt.Printf("  · %s [%s] %s\n", d.Name, d.DeviceID, np)
				}
				// Make the first device primary and pause it, as a demo.
				if len(devices) > 0 {
					c.SetPrimary(devices[0].DeviceID)
					c.Pause(devices[0].DeviceID)
				}
			},
			NowPlaying: func(id, name string, t rocksky.RemoteNowPlaying) {
				fmt.Printf("♪ %s: %s — %s\n", name, t.Artist, t.Title)
			},
			Status:         func(id, name, status string) { fmt.Printf("● %s: %s\n", name, status) },
			PrimaryChanged: func(id string) { fmt.Printf("★ primary → %s\n", id) },
		},
	})
	go c.Run(ctx)

	fmt.Println("controller connected — listening for devices (Ctrl-C to quit)…")
	<-ctx.Done()
}
