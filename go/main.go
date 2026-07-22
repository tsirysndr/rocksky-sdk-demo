// Rocksky Go SDK demo — a tour of the AppView read queries (no auth).
package main

import (
	"context"
	"encoding/json"
	"fmt"

	"github.com/tsirysndr/rocksky/sdk/go/rocksky"
)

// A sample actor with plenty of history.
const actor = "did:plc:7vdlgi2bflelz7mmuxoqjfcr"

func main() {
	ctx := context.Background()
	c := rocksky.NewClient("")

	// Platform totals.
	s, err := c.GlobalStats(ctx)
	if err != nil {
		panic(err)
	}
	fmt.Printf("global: %d scrobbles · %d users · %d tracks\n", s.Scrobbles, s.Users, s.Tracks)

	// Charts over a typed date window — this past week.
	fmt.Println("\ntop tracks this week:")
	tt, _ := c.TopTracksInterval(ctx, 5, 0, rocksky.LastDays(7))
	for _, t := range tt {
		fmt.Printf("  %s — %s\n", t.Artist, t.Title)
	}

	// Top artists, all-time.
	fmt.Println("\ntop artists (all-time):")
	ta, _ := c.TopArtists(ctx, 5, 0)
	for _, a := range ta {
		fmt.Printf("  %s · %d plays\n", a.Name, a.PlayCount)
	}

	// Catalog + drill down into one album's tracklist.
	albums, _ := c.CatalogAlbums(ctx, 3, 0, "")
	fmt.Println("\nalbums:")
	for _, al := range albums {
		fmt.Printf("  %s — %s\n", al.Artist, al.Title)
	}
	if len(albums) > 0 && albums[0].URI != "" {
		fmt.Printf("tracks on %q:\n", albums[0].Title)
		tracks, _ := c.AlbumTracks(ctx, albums[0].URI)
		for _, t := range tracks {
			fmt.Printf("  %d. %s\n", t.TrackNumber, t.Title)
		}
	}

	// Match a bare title + artist to full canonical metadata.
	if mraw, err := c.MatchSong(ctx, "Chaser", "Calibro 35", "", ""); err == nil {
		var mm map[string]any
		_ = json.Unmarshal(mraw, &mm)
		fmt.Printf("\nmatch \"Chaser\" / Calibro 35 -> %v · %vms · mbId %v\n", mm["album"], mm["duration"], mm["mbId"])
	}

	// An actor: profile, loved songs, and social graph.
	profile, _ := c.Profile(ctx, actor)
	fmt.Printf("\nactor: %s\n", profile.Handle)

	// Totals come from stats; LovedSongs returns a page (here, a 3-item sample).
	raw, _ := c.Get(ctx, "app.rocksky.stats.getStats", map[string]any{"did": actor})
	var stats map[string]any
	_ = json.Unmarshal(raw, &stats)

	loved, _ := c.LovedSongs(ctx, actor, 3, 0)
	follows, _ := c.Follows(ctx, actor, 100, "")
	followers, _ := c.Followers(ctx, actor, 100, "")
	fmt.Printf("  loved songs: %v (showing %d)\n", stats["lovedTracks"], len(loved))
	fmt.Printf("  follows: %d · followers: %d\n", len(follows), len(followers))

	// Universal escape hatch — any read query by nsid returns raw JSON.
	keys := make([]string, 0, len(stats))
	for k := range stats {
		keys = append(keys, k)
	}
	fmt.Printf("\nget() escape hatch — stats keys: %v\n", keys)

	// Identity hash — identical across every Rocksky SDK.
	fmt.Println("\nsong hash:", rocksky.SongHash("Chaser", "Calibro 35", "Jazzploitation"))
}
