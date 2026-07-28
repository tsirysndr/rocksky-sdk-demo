# Rocksky Ruby SDK demo — a remote controller (a remote UI).
#
#   ROCKSKY_TOKEN=<access-token> ruby remote_controller.rb
#
# Observes the user's devices (device snapshot / now-playing / status / queue)
# and drives them: on the first device it sees, it makes it primary then pauses.
require "rocksky"

token = ENV["ROCKSKY_TOKEN"]
abort "set ROCKSKY_TOKEN to a Rocksky access token first" if token.nil? || token.empty?

# --- Controller: a remote UI that observes & drives players ----------------
controller = Rocksky::RemoteController.connect(token, "Demo Controller")

first_device = nil

controller.on(:devices) do |e|
  puts "devices (primary=#{e[:primaryDevice].inspect}):"
  (e[:devices] || []).each { |d| puts "  #{d[:name]} (#{d[:deviceId]})" }

  # Drive the first device we see: make it primary, then pause it.
  if first_device.nil? && (d = (e[:devices] || []).first)
    first_device = d[:deviceId]
    puts "→ set_primary + pause #{d[:name]} (#{first_device})"
    controller.set_primary(first_device)
    controller.pause(first_device)
  end
end
controller.on(:now_playing) do |e|
  t = e[:track] || {}
  puts "#{e[:deviceName]} ▸ #{t[:artist]} — #{t[:title]}"
end
controller.on(:status) { |e| puts "#{e[:deviceName]} status: #{e[:status]}" }
controller.on(:queue)  { |e| puts "#{e[:deviceName]} queue @#{e[:index]} (#{(e[:queue] || []).size})" }
controller.listen # background thread dispatching incoming events

puts "controller \"Demo Controller\" connected — watching for devices (Ctrl-C to stop)…"

# Let events flow until Ctrl-C, then tear down. Don't `trap("INT")` with a
# non-exiting handler — bare `sleep` resumes after a trap, so the process would
# hang. Ruby's default SIGINT raises Interrupt in the main thread; rescue it.
begin
  sleep
rescue Interrupt
  puts "\nstopping…"
end
controller.disconnect
controller.close
