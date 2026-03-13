#!/usr/bin/env zsh
# Simple management script for Airflow.app (macOS)
# Supports: -s|--status, -o|--open, -c|--close

APP_PATHS=(/System/Volumes/Data/Applications/Airflow.app /Applications/Airflow.app "$HOME/Applications/Airflow.app")

find_app() {
	for p in "${APP_PATHS[@]}"; do
		if [ -d "$p" ]; then
			printf '%s' "$p"
			return 0
		fi
	done
	return 1
}

is_running() {
	local res
	res=$(osascript -e 'tell application "System Events" to (name of processes) contains "Airflow"' 2>/dev/null) || res="false"
	printf '%s' "$res"
}

cmd_status() {
	local app
	if app=$(find_app); then
		echo "Airflow installed: yes ($app)"
	else
		echo "Airflow installed: no"
	fi

	local running
	running=$(is_running)
	if [ "$running" = "true" ]; then
		echo "Airflow running: yes"
	else
		echo "Airflow running: no"
	fi
}

cmd_open() {
	local app
	if ! app=$(find_app); then
		echo "Airflow not found in expected locations." >&2
		return 2
	fi

	if open -a "$app" >/dev/null 2>&1; then
		sleep 1
		if [ "$(is_running)" = "true" ]; then
			echo "Airflow opened successfully."
			return 0
		fi
		# Try opening by app name as fallback
		open -a "Airflow" >/dev/null 2>&1 || true
		sleep 1
		if [ "$(is_running)" = "true" ]; then
			echo "Airflow opened successfully."
			return 0
		fi
		echo "Failed to start Airflow." >&2
		return 1
	else
		echo "Failed to open Airflow (open command failed)." >&2
		return 1
	fi
}

cmd_close() {
	if [ "$(is_running)" != "true" ]; then
		echo "Airflow is not running."
		return 0
	fi

	osascript -e 'tell application "Airflow" to quit' >/dev/null 2>&1 || true

	for i in {1..10}; do
		sleep 1
		if [ "$(is_running)" != "true" ]; then
			echo "Airflow closed gracefully."
			return 0
		fi
	done

	pkill -x Airflow >/dev/null 2>&1 || true
	sleep 1
	if [ "$(is_running)" != "true" ]; then
		echo "Airflow terminated."
		return 0
	fi

	pkill -9 -x Airflow >/dev/null 2>&1 || true
	sleep 1
	if [ "$(is_running)" != "true" ]; then
		echo "Airflow force-killed."
		return 0
	fi

	echo "Failed to stop Airflow." >&2
	return 1
}

usage() {
	cat <<-USAGE
Usage: airflow [options]

Options:
	-s, --status    Show installation and running status (default)
	-o, --open      Open Airflow.app
	-c, --close     Close Airflow.app completely
	-h, --help      Show this help
USAGE
}

if [ $# -eq 0 ]; then
	ACTION="status"
else
	ACTION=""
	while [ $# -gt 0 ]; do
		case "$1" in
			-s|--status)
				ACTION="status"; shift ;;
			-o|--open)
				ACTION="open"; shift ;;
			-c|--close)
				ACTION="close"; shift ;;
			-h|--help)
				usage; exit 0 ;;
			*)
				echo "Unknown option: $1" >&2; usage; exit 2 ;;
		esac
	done
fi

case "$ACTION" in
	status)
		cmd_status
		;;
	open)
		cmd_open
		;;
	close)
		cmd_close
		;;
	*)
		cmd_status
		;;
esac

# EOF
