#!/usr/bin/env python3

import os
import signal
import subprocess
import sys
import socket
from pathlib import Path

from PyQt6.QtCore import QTimer
from PyQt6.QtWidgets import (
    QApplication,
    QCheckBox,
    QComboBox,
    QHBoxLayout,
    QLabel,
    QLineEdit,
    QMainWindow,
    QPushButton,
    QVBoxLayout,
    QWidget,
)


FORK_LUANTI = Path.home() / "repos" / "luanti" / "bin" / "luanti"
SNAP_LUANTI = Path("/snap/bin/luanti")
LUANTI = FORK_LUANTI if FORK_LUANTI.exists() else SNAP_LUANTI
WORLD = Path.home() / "wobble-worlds" / "wobble-together"
CLIENT_DIR = Path.home() / "wobble-clients"
SERVER_CONFIG = CLIENT_DIR / "server.conf"
PORT = 30000

KEYBOARD_CONFIG = CLIENT_DIR / "player1.conf"
GAMEPAD_CONFIG = CLIENT_DIR / "player2.conf"


class RunnerWindow(QMainWindow):
    def __init__(self):
        super().__init__()
        self.setWindowTitle("Wobble Wheels Runner")
        self.setMinimumWidth(430)

        self.server_process = None
        self.player_processes = {}
        self.player_threads = {}
        self.running = False

        central = QWidget()
        self.setCentralWidget(central)
        layout = QVBoxLayout(central)

        layout.addWidget(QLabel("Server"))
        self.server_status = QLabel("Stopped")
        layout.addWidget(self.server_status)
        self.local_address_label = QLabel(
            f"Local address: {self.get_local_ip_address()}"
        )
        layout.addWidget(self.local_address_label)
        layout.addWidget(QLabel(f"Server port: {PORT}"))

        layout.addWidget(QLabel("Players"))
        self.player_rows = []
        for index in range(1, 3):
            row = QHBoxLayout()

            enabled = QCheckBox("Player")
            enabled.setChecked(True)
            name = QLineEdit("Rubble" if index == 1 else "Sky")
            controller = QComboBox()
            controller.addItems([
                "Keyboard AWSD",
                "Keyboard Arrows",
                "Game controller",
            ])

            if index == 1:
                controller.setCurrentText("Keyboard Arrows")
            else:
                controller.setCurrentText("Game controller")

            background_input = QCheckBox("Background SDL input")
            background_input.setChecked(True)

            row.addWidget(enabled)
            row.addWidget(QLabel("Name"))
            row.addWidget(name)
            row.addWidget(QLabel("Controls"))
            row.addWidget(controller)
            row.addWidget(background_input)

            layout.addLayout(row)
            self.player_rows.append(
                (enabled, name, controller, background_input)
            )

        buttons = QHBoxLayout()
        self.start_button = QPushButton("Start")
        self.stop_button = QPushButton("Stop")
        self.stop_button.setEnabled(False)
        self.kill_button = QPushButton("Kill all Luanti")
        self.start_button.clicked.connect(self.start_all)
        self.stop_button.clicked.connect(self.stop_all)
        self.kill_button.clicked.connect(self.kill_all_luanti)
        buttons.addWidget(self.start_button)
        buttons.addWidget(self.stop_button)
        buttons.addWidget(self.kill_button)
        layout.addLayout(buttons)

        self.timer = QTimer(self)
        self.timer.timeout.connect(self.manage_players)
        self.timer.setInterval(250)

    def get_local_ip_address(self):
        try:
            with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as connection:
                connection.connect(("192.0.2.1", 80))
                return connection.getsockname()[0]
        except OSError:
            try:
                return socket.gethostbyname(socket.gethostname())
            except OSError:
                return "127.0.0.1"

    def generate_player_config(
            self, index, name, controller, background_input):
        template = GAMEPAD_CONFIG if controller == "Game controller" else KEYBOARD_CONFIG
        config_path = CLIENT_DIR / f"gui-player-{index}.conf"

        lines = template.read_text(encoding="utf-8").splitlines()
        replaced_name = False
        replaced_gui_scaling = False
        replaced_background_input = False
        output = []

        for line in lines:
            if line.strip().startswith("name "):
                output.append(f"name = {name}")
                replaced_name = True
            elif line.strip().startswith("gui_scaling "):
                output.append("gui_scaling = 2.0")
                replaced_gui_scaling = True
            elif line.strip().startswith("allow_background_input "):
                output.append(
                    f"allow_background_input = "
                    f"{'true' if background_input else 'false'}"
                )
                replaced_background_input = True
            elif controller == "Keyboard Arrows" and line.strip().startswith("keymap_forward "):
                output.append("keymap_forward = SYSTEM_SCANCODE_82")
            elif controller == "Keyboard Arrows" and line.strip().startswith("keymap_backward "):
                output.append("keymap_backward = SYSTEM_SCANCODE_81")
            elif controller == "Keyboard Arrows" and line.strip().startswith("keymap_left "):
                output.append("keymap_left = SYSTEM_SCANCODE_80")
            elif controller == "Keyboard Arrows" and line.strip().startswith("keymap_right "):
                output.append("keymap_right = SYSTEM_SCANCODE_79")
            else:
                output.append(line)

        if not replaced_name:
            output.append(f"name = {name}")
        if not replaced_gui_scaling:
            output.append("gui_scaling = 2.0")
        if not replaced_background_input:
            output.append(
                f"allow_background_input = "
                f"{'true' if background_input else 'false'}"
            )

        config_path.write_text("\n".join(output) + "\n", encoding="utf-8")
        return config_path

    def start_process(self, args, background_input=None):
        environment = os.environ.copy()
        if background_input is not None:
            environment["SDL_JOYSTICK_ALLOW_BACKGROUND_EVENTS"] = (
                "1" if background_input else "0"
            )
        return subprocess.Popen(
            args,
            env=environment,
            start_new_session=True,
        )

    def descendant_pids(self, process):
        descendants = {process.pid}
        changed = True
        while changed:
            changed = False
            for proc_dir in Path("/proc").iterdir():
                if not proc_dir.name.isdigit():
                    continue
                try:
                    stat = (proc_dir / "stat").read_text(errors="replace")
                    close_paren = stat.rfind(")")
                    fields = stat[close_paren + 2:].split()
                    parent_pid = int(fields[1])
                except (OSError, ValueError, IndexError):
                    continue
                pid = int(proc_dir.name)
                if parent_pid in descendants and pid not in descendants:
                    descendants.add(pid)
                    changed = True
        return descendants

    def set_player_window_title(self, process, player_name):
        try:
            window_list = subprocess.run(
                ["xwininfo", "-root", "-tree"],
                capture_output=True,
                text=True,
                timeout=2,
                check=False,
            ).stdout
        except (FileNotFoundError, subprocess.TimeoutExpired):
            return

        pids = self.descendant_pids(process)
        for line in window_list.splitlines():
            fields = line.strip().split()
            if not fields or not fields[0].startswith("0x"):
                continue
            window_id = fields[0]
            try:
                result = subprocess.run(
                    ["xprop", "-id", window_id, "_NET_WM_PID"],
                    capture_output=True,
                    text=True,
                    timeout=1,
                    check=False,
                ).stdout
            except (FileNotFoundError, subprocess.TimeoutExpired):
                continue

            if " = " not in result:
                continue
            try:
                window_pid = int(result.rsplit("=", 1)[1].strip())
            except ValueError:
                continue
            if window_pid not in pids:
                continue

            title = f"Luanti - {player_name}"
            subprocess.run(
                ["xprop", "-id", window_id, "-set", "_NET_WM_NAME", title],
                capture_output=True,
                timeout=1,
                check=False,
            )
            subprocess.run(
                ["xprop", "-id", window_id, "-set", "WM_NAME", title],
                capture_output=True,
                timeout=1,
                check=False,
            )

    def start_all(self):
        if self.running:
            return

        if not LUANTI.exists():
            self.server_status.setText(f"Luanti not found: {LUANTI}")
            return

        WORLD.mkdir(parents=True, exist_ok=True)
        CLIENT_DIR.mkdir(parents=True, exist_ok=True)
        SERVER_CONFIG.write_text(
            "bind_address = 0.0.0.0\nserver_announce = false\n",
            encoding="utf-8",
        )

        self.running = True
        self.server_status.setText("Starting...")
        self.start_button.setEnabled(False)
        self.stop_button.setEnabled(True)

        self.server_process = self.start_process([
            str(LUANTI),
            "--server",
            "--gameid", "wooble_wheels",
            "--world", str(WORLD),
            "--config", str(SERVER_CONFIG),
            "--port", str(PORT),
        ])

        QTimer.singleShot(2000, self.start_players)

    def start_players(self):
        if not self.running:
            return

        for index, (enabled, name, controller, background_input) in enumerate(
                self.player_rows, start=1):
            if not enabled.isChecked():
                continue

            player_name = name.text().strip()
            if not player_name:
                continue

            config_path = self.generate_player_config(
                index,
                player_name,
                controller.currentText(),
                background_input.isChecked(),
            )
            process = self.start_process([
                str(LUANTI),
                "--go",
                "--address", "127.0.0.1",
                "--port", str(PORT),
                "--name", player_name,
                "--config", str(config_path),
            ], background_input.isChecked())
            self.player_processes[index] = process
            self.player_threads[index] = (
                player_name,
                config_path,
                background_input.isChecked(),
            )

        self.server_status.setText("Running")
        QTimer.singleShot(3000, self.update_player_window_titles)
        self.timer.start()

    def update_player_window_titles(self):
        if not self.running:
            return
        for index, process in self.player_processes.items():
            if index in self.player_threads:
                player_name = self.player_threads[index][0]
                self.set_player_window_title(process, player_name)

    def manage_players(self):
        if not self.running:
            return

        for index, process in list(self.player_processes.items()):
            if process.poll() is None:
                continue

            player_name, config_path, background_input = self.player_threads[index]
            process = self.start_process([
                str(LUANTI),
                "--name", player_name,
                "--config", str(config_path),
            ], background_input)
            self.player_processes[index] = process
        else:
            self.update_player_window_titles()

    def stop_process(self, process):
        if process is None:
            return
        if process.poll() is not None:
            return
        try:
            os.killpg(process.pid, signal.SIGTERM)
        except ProcessLookupError:
            pass

    def stop_all(self):
        self.running = False
        self.timer.stop()

        for process in self.player_processes.values():
            self.stop_process(process)
        self.stop_process(self.server_process)

        self.player_processes.clear()
        self.player_threads.clear()
        self.server_process = None
        self.server_status.setText("Stopped")
        self.stop_button.setEnabled(False)
        self.start_button.setEnabled(True)

    def kill_all_luanti(self):
        self.stop_all()

        for proc_dir in Path("/proc").iterdir():
            if not proc_dir.name.isdigit():
                continue
            try:
                cmdline = (proc_dir / "cmdline").read_bytes().replace(b"\0", b" ")
            except (PermissionError, FileNotFoundError, ProcessLookupError):
                continue

            command = cmdline.decode(errors="replace")
            if "luanti" not in command.lower():
                continue

            try:
                os.kill(int(proc_dir.name), signal.SIGKILL)
            except (PermissionError, ProcessLookupError):
                continue

        self.server_status.setText("Stopped (all Luanti processes killed)")

    def closeEvent(self, event):
        self.stop_all()
        super().closeEvent(event)


def main():
    app = QApplication(sys.argv)
    window = RunnerWindow()
    window.show()
    sys.exit(app.exec())


if __name__ == "__main__":
    main()
