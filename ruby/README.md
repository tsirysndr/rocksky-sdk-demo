# Rocksky Ruby SDK — demo

```sh
bundle install     # or: gem install rocksky
ruby demo.rb
```

Installs [`rocksky`](https://rubygems.org/gems/rocksky) from RubyGems.

## Remote control

Two authenticated examples that speak the remote-control protocol. Both need a
Rocksky access token in `ROCKSKY_TOKEN` (they exit early if it's unset):

```sh
# A controllable device that advertises a now-playing track and prints commands:
ROCKSKY_TOKEN=<access-token> ruby remote_player.rb

# A remote UI that watches devices and, on the first one it sees, makes it
# primary then pauses it:
ROCKSKY_TOKEN=<access-token> ruby remote_controller.rb
```

Run the player in one terminal and the controller in another to see them talk.
