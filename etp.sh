#!/usr/bin/env bash

# ===============================
# ETP - Explain This Process (Improved)
# ===============================

# --- Colors ---
RESET="\e[0m"
BOLD="\e[1m"

BLUE="\e[34m"
CYAN="\e[36m"
GREEN="\e[32m"
YELLOW="\e[33m"
MAGENTA="\e[35m"
RED="\e[31m"

# --- Input ---
read -rp "Enter PID or process name: " INPUT

# Resolve PID
if [[ "$INPUT" =~ ^[0-9]+$ ]]; then
    PID="$INPUT"
else
    PID=$(pgrep -n "$INPUT")
fi

if [[ -z "$PID" ]]; then
    echo -e "${RED}Error:${RESET} no matching process found."
    exit 1
fi

if [[ ! -d "/proc/$PID" ]]; then
    echo -e "${RED}Error:${RESET} process $PID does not exist."
    exit 1
fi

# --- Info Gathering ---
PROC_NAME=$(ps -p "$PID" -o comm=)
USER_NAME=$(ps -p "$PID" -o user=)
CMDLINE=$(tr '\0' ' ' < /proc/$PID/cmdline)

PARENT=$(ps -o ppid= -p "$PID" | xargs)
BIN_PATH=$(readlink -f /proc/$PID/exe 2>/dev/null)

# Improved systemd unit detection
UNIT=$(systemctl status "$PID" 2>/dev/null | grep -oP 'Loaded:\s+\K[^\s;]+' | head -n 1)
UNIT=${UNIT:-"(none)"}

# Cgroup/container context
if [[ -f /proc/$PID/cgroup ]]; then
    CGROUP=$(cat /proc/$PID/cgroup | head -n 1)
else
    CGROUP="(unknown)"
fi

# Process tree (forest)
TREE=$(ps -o pid,ppid,cmd --forest -p "$PID" | sed '1d')

# Children / Siblings
CHILDREN=$(pgrep -P "$PID")
SIBLINGS=$(pgrep -P "$PARENT" | grep -v "^$PID$")

# Open files (Lsof + fallback)
OPEN_FILES=$(lsof -p "$PID" 2>/dev/null | awk 'NR>1 {print $9}')

if [[ -z "$OPEN_FILES" ]]; then
    # Fallback to /proc fd listing
    if ls /proc/$PID/fd >/dev/null 2>&1; then
        OPEN_FILES=$(ls -l /proc/$PID/fd 2>/dev/null | awk '{print $9 " -> " $11}')
    fi
fi

OPEN_FILES=${OPEN_FILES:-"(none)"}

# Network connections
CONNS=$(ss -tupan 2>/dev/null | grep -w "$PID" || echo "(none)")

# Environment variables (safe detection)
RAW_ENV=$(tr '\0' '\n' < /proc/$PID/environ 2>/dev/null)
if [[ -z "$RAW_ENV" ]]; then
    ENVVARS="(none)"
else
    ENVVARS="$RAW_ENV"
fi

# --- Utility: section header ---
section() {
    echo -e "${BOLD}${CYAN}== $1 ==${RESET}"
}

# --- Utility: table row ---
row() {
    printf "${BOLD}${YELLOW}%-20s${RESET} %s\n" "$1" "$2"
}

clear
echo -e "${BOLD}${GREEN}Explain This Process (ETP)${RESET}"
echo -e "${MAGENTA}Process:${RESET} $PROC_NAME  ${MAGENTA}PID:${RESET} $PID"
echo

# General Info
section "General Info"
row "Process Name:" "$PROC_NAME"
row "PID:" "$PID"
row "User:" "$USER_NAME"
row "Cmdline:" "$CMDLINE"
row "Binary Path:" "$BIN_PATH"
row "Systemd Unit:" "$UNIT"
row "Cgroup/Container:" "$CGROUP"
echo

# Process Tree
section "Process Tree"
echo -e "${GREEN}${TREE}${RESET}"
echo

# Parent, siblings, children
section "Parent & Relatives"
row "Parent PID:" "$PARENT"
echo

echo -e "${YELLOW}Siblings:${RESET}"
echo -e "${SIBLINGS:-"(none)"}"
echo

echo -e "${YELLOW}Children:${RESET}"
echo -e "${CHILDREN:-"(none)"}"
echo

# Open Files
section "Open Files"
echo -e "$OPEN_FILES"
echo

# Network Connections
section "Network Connections"
echo "$CONNS"
echo

# Environment Variables
section "Environment Variables"
echo "$ENVVARS"
echo

exit 0
