# Rocksky Python SDK — demo

```sh
pip install rocksky        # or: uv sync
python main.py
```

Installs [`rocksky`](https://pypi.org/project/rocksky/) from PyPI.

## Remote player + controller

These two examples drive Rocksky's remote-control link and need a real access
token in `ROCKSKY_TOKEN` (they exit right away if it is unset). Run
`rocksky login` to get your access token:

```sh
export ROCKSKY_TOKEN=...

python remote_player.py       # advertise a device + react to commands
python remote_controller.py   # list devices, observe state, send a control
```

Run them in two terminals (same token) to watch both sides talk, or control
`remote_player.py` from the Rocksky miniplayer.
