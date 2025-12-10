# 🐳 Docker Manager CLI

![Bash](https://img.shields.io/badge/Language-Bash-4EAA25?style=flat-square&logo=gnu-bash&logoColor=white)
![Docker](https://img.shields.io/badge/Platform-Docker-2496ED?style=flat-square&logo=docker&logoColor=white)
![macOS](https://img.shields.io/badge/OS-macOS%20%7C%20Linux-000000?style=flat-square&logo=apple&logoColor=white)

A lightweight, responsive Terminal User Interface (TUI) for managing Docker resources. Designed to help developers visualize disk usage and safely reclaim storage space without memorizing complex CLI commands.

---

## ✨ Features

- **📊 Dynamic Dashboard:** Real-time overview of running containers, images, volumes, and networks.
- **📐 Responsive UI:** Automatically adjusts to your terminal window size.
- **🔍 Deep Inspection:**
  - View all containers with status and ports.
  - List images sorted by size (find the space hogs).
  - Identify dangling volumes.
- **🧹 Tiered Cleanup:**
  - **Safe Clean:** Removes build cache and stopped containers.
  - **Deep Image Clean:** Removes unused images (great for reclaiming GBs).
  - **Volume Prune:** Target specifically dangling volumes.
  - **Nuclear Option:** A "Factory Reset" for your Docker environment.

---

## 🚀 Installation

### Option 1: Quick Run

1.  Save the script as `docker-manager.sh`.
2.  Make it executable:
    ```bash
    chmod +x docker-manager.sh
    ```
3.  Run it:
    ```bash
    ./docker-manager.sh
    ```

### Option 2: Install Globally (Recommended)

Run it from anywhere in your terminal by typing `dockerman`.

1.  Move the script to your bin folder:
    ```bash
    sudo mv docker-manager.sh /usr/local/bin/dockerman
    ```
2.  Make sure it's executable:
    ```bash
    sudo chmod +x /usr/local/bin/dockerman
    ```
3.  **Now you can just type:**
    ```bash
    dockerman
    ```

---

## 📖 Usage Guide

When you launch the tool, you will see the main dashboard:

### 🔍 Inspect Menu

| Option | Description                                                 |
| :----- | :---------------------------------------------------------- |
| `v1`   | **List Containers**: Shows ID, Image, Status, and Ports.    |
| `v2`   | **List Images**: Sorted by size (largest at bottom).        |
| `v3`   | **List Volumes**: Shows volume names and mount points.      |
| `v5`   | **Disk Usage**: A detailed breakdown of Docker's footprint. |

### 🧹 Cleanup Menu

| Option | Description                                                    | Risk Level  |
| :----- | :------------------------------------------------------------- | :---------- |
| `1`    | **Safe Clean**: Removes Build Cache & Stopped Containers.      | 🟢 Low      |
| `2`    | **Image Clean**: Removes images not currently in use.          | 🟡 Medium   |
| `3`    | **Prune Volumes**: Deletes volumes not attached to containers. | 🟠 High     |
| `99`   | **Nuclear Option**: Deletes EVERYTHING not running.            | 🔴 Critical |

---

## ⚙️ Requirements

- **OS:** macOS (Intel/Apple Silicon) or Linux.
- **Dependencies:**
  - `docker` (Must be installed and running).
  - `bash` (Standard on most systems).
  - `tput` (For UI formatting).

---

## ⚠️ Warning

**The "Nuclear Option" (99) is destructive.**
It will remove all stopped containers, unused images, networks, and volumes. Only use this if you want to essentially reset Docker to a fresh state. Always check your **Volumes (v3)** before pruning if you have important database data.

---

## 📝 License

This project is open source. Feel free to modify and distribute.
