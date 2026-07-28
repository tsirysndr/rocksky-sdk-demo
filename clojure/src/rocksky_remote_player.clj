(ns rocksky-remote-player
  "Remote player demo: register a controllable device, advertise a now-playing
  track, and print the commands a controller sends.

  Run:  ROCKSKY_TOKEN=… clojure -M:remote-player"
  (:require [rocksky.remote :as remote]))

(defn -main [& _]
  (let [token (System/getenv "ROCKSKY_TOKEN")]
    (when-not token
      (println "Set ROCKSKY_TOKEN to a Rocksky access token first.")
      (System/exit 1))
    (let [player (remote/connect-player token "Demo Player")]
      (remote/listen player
                     {:play        (fn [] (println "[player] ▶ play"))
                      :pause       (fn [] (println "[player] ⏸ pause"))
                      :next        (fn [] (println "[player] ⏭ next"))
                      :previous    (fn [] (println "[player] ⏮ previous"))
                      :seek        (fn [ms] (println "[player] ⏩ seek" ms "ms"))
                      :queue-jump  (fn [i] (println "[player] queue-jump" i))
                      :queue-remove(fn [i] (println "[player] queue-remove" i))
                      :enqueue     (fn [c] (println "[player] enqueue" (count (:tracks c))
                                                    "track(s), mode" (:mode c)))
                      :error       (fn [t] (println "[player] error:" (.getMessage t)))})
      ;; Advertise a hard-coded now-playing track + transport state + queue.
      (remote/set-now-playing player {:title "Chaser" :artist "Calibro 35"
                                      :album "Jazzploitation" :durationMs 214000
                                      :elapsedMs 0 :isPlaying true})
      (remote/set-status player :playing)
      (remote/set-queue player
                        [{:title "Chaser" :artist "Calibro 35" :durationMs 214000}]
                        0)
      (println "connected as \"Demo Player\" — listening for commands 60s (Ctrl-C to stop)…")
      (Thread/sleep 60000)
      (remote/disconnect player)
      (remote/close player)
      (shutdown-agents)
      (println "done."))))
