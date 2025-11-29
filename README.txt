ETP - Explain This Process

etp.sh is a lightweight, terminal-based process introspection tool for Linux systems.
It is designed for sysadmins, security analysts, SREs, or power users who need an immediate, detailed view into a specific process.

Project Name: ETP  
Script Name: etp.sh

Overview

ETP provides structured, color-coded output to help you quickly understand what a process is doing, who owns it, how it's connected to the system, and what resources it's using.

Key Features

- Prompt for a PID or process name (resolves latest match).
- Displays:
  - Process name and PID.
  - Full command line.
  - Binary path.
  - Parent, siblings, and children (process tree).
  - Systemd unit and cgroup/container context.
  - Open file descriptors (with fallback if lsof fails).
  - Network connections (via ss).
  - Environment variables (strict filtering for valid KEY=value).
- Color-coded and table-aligned terminal output for readability.

Usage

1. Make the script executable: chmod +x etp.sh

2. Run the script: ./etp.sh

3. Enter either a process name or PID when prompted.

Requirements

- Bash
- Standard Linux tools: ps, pgrep, readlink, ss, lsof, awk, grep, sed
- Optional: systemctl (for systemd unit detection)

Limitations

- Only the latest matching process name is resolved (via pgrep -n).
- Some information may be limited or unavailable for sandboxed/containerized processes.
- Root privileges may be required to access full file descriptor or network information.

Legal Disclaimer

This script is provided "as is", without warranty of any kind, express or implied.
In no event shall the authors or contributors be held liable for any damages or consequences arising from the use of this software.

You are solely responsible for understanding and complying with your organization's security policies and any applicable laws when using this tool.