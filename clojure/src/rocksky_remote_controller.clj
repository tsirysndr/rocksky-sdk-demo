(ns rocksky-remote-controller
  "Remote controller demo: observe devices/now-playing/status/queue, then pick
  the first device it sees as primary and pause it.

  Run:  ROCKSKY_TOKEN=… clojure -M:remote-controller"
  (:require [rocksky.remote :as remote]))

(defn -main [& _]
  (let [token (System/getenv "ROCKSKY_TOKEN")]
    (when-not token
      (println "Set ROCKSKY_TOKEN to a Rocksky access token first.")
      (System/exit 1))
    (let [ctl (remote/connect-controller token "Demo Controller")]
      (remote/listen ctl
                     {:devices     (fn [e]
                                     (println "[controller] devices:"
                                              (mapv #(get % "name") (get e "devices")))
                                     ;; On the first device seen: make it primary, then pause it.
                                     (when-let [d (first (get e "devices"))]
                                       (let [id (get d "deviceId")]
                                         (remote/set-primary ctl id)
                                         (remote/pause ctl id))))
                      :now-playing (fn [e] (println "[controller] now-playing on"
                                                    (get e "deviceName") "→"
                                                    (get-in e ["track" "title"])))
                      :status      (fn [e] (println "[controller] status" (get e "status")
                                                    "on" (get e "deviceName")))
                      :queue       (fn [e] (println "[controller] queue index" (get e "index")))
                      :error       (fn [t] (println "[controller] error:" (.getMessage t)))})
      (println "connected as \"Demo Controller\" — listening for events 60s (Ctrl-C to stop)…")
      (Thread/sleep 60000)
      (remote/disconnect ctl)
      (remote/close ctl)
      (shutdown-agents)
      (println "done."))))
