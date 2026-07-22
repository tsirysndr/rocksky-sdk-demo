(ns rocksky-demo
  (:require [rocksky.core :as rk]))

(def actor "did:plc:7vdlgi2bflelz7mmuxoqjfcr")

(defn -main [& _]
  ;; Platform totals.
  (let [s (rk/global-stats)]
    (println (format "global: %s scrobbles · %s users · %s tracks"
                     (get s "scrobbles") (get s "users") (get s "tracks"))))

  ;; Charts over a typed date window — this past week.
  (println "\ntop tracks this week:")
  (doseq [t (rk/top-tracks-interval 5 0 [:days 7])]
    (println (format "  %s — %s" (get t "artist") (get t "title"))))

  ;; Top artists, all-time.
  (println "\ntop artists (all-time):")
  (doseq [a (rk/top-artists-interval 5 0 :all)]
    (println (format "  %s · %s plays" (get a "name") (get a "playCount"))))

  ;; The whole read-query catalog is reachable via query(nsid, params).
  (let [albums (get (rk/query "app.rocksky.album.getAlbums" {:limit 3}) "albums")]
    (println "\nalbums:")
    (doseq [al albums]
      (println (format "  %s — %s" (get al "artist") (get al "title"))))
    (when-let [uri (get (first albums) "uri")]
      (println (format "tracks on \"%s\":" (get (first albums) "title")))
      (doseq [t (get (rk/query "app.rocksky.album.getAlbumTracks" {:uri uri}) "tracks")]
        (println (format "  %s. %s" (get t "trackNumber") (get t "title"))))))

  ;; Match a bare title + artist to full canonical metadata.
  (let [mm (rk/match-song "Chaser" "Calibro 35")]
    (println (format "\nmatch \"Chaser\" / Calibro 35 -> %s · %sms · mbId %s"
                     (get mm "album") (get mm "duration") (get mm "mbId"))))

  ;; An actor: profile + follow graph.
  (let [profile (rk/profile actor)
        follows (get (rk/query "app.rocksky.graph.getFollows" {:actor actor :limit 100}) "follows")]
    (println (format "\nactor: %s" (or (get profile "handle") actor)))
    (println (format "  follows: %s" (count follows))))

  ;; Identity hash — identical across every Rocksky SDK.
  (println "\nsong hash:" (rk/song-hash "Chaser" "Calibro 35" "Jazzploitation"))
  (shutdown-agents))
