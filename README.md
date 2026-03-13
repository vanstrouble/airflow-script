# Airflow.app management script

A small macOS `zsh` helper to check, open, and close Airflow.app.

## Quick start

- Make executable: `chmod +x airflow-script.zsh`
- Run directly: `./airflow-script.zsh` (shows status by default)
- Or use flags:
	- `-s, --status`  Show installation and running status (default)
	- `-o, --open`    Open Airflow.app
	- `-c, --close`   Close Airflow.app completely

Notes
-----
- The script checks common install locations and uses `osascript`/`open`/`pkill` to manage the app.
- To run from anywhere, move it into your `PATH` (for example `/usr/local/bin`).

License
-------
Provided as-is for personal use.
