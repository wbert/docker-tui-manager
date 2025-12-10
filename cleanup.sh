#!/bin/bash

# Colors and formatting
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
DIM='\033[2m'
NC='\033[0m'

# Box drawing characters
BOX_TL="╔" BOX_TR="╗" BOX_BL="╚" BOX_BR="╝"
BOX_H="═" BOX_V="║" BOX_VR="╠" BOX_VL="╣"

# Get terminal dimensions
get_width() {
  tput cols 3>/dev/null || echo 80
}

# Draw a box line
draw_line() {
  local char=$1
  local width=$(get_width)
  printf "%${width}s\n" | tr ' ' "$char"
}

# Pause with custom message
pause() {
  echo -e "\n${DIM}[Press Enter to return to menu]${NC}"
  read
}

# Confirmation prompt
confirm_action() {
  local message=$1
  echo -e "\n${YELLOW}⚠ ${message}${NC}"
  read -p "Type 'yes' to confirm: " confirm
  [ "$confirm" == "yes" ]
}

# Get Docker stats with error handling
get_docker_stats() {
  if ! docker info &>/dev/null; then
    echo "ERR"
    return 1
  fi

  local running=$(docker ps -q | wc -l)
  local containers_stopped=$(docker ps -aq | wc -l)
  local containers_stopped=$((containers_stopped - running))
  local images=$(docker images -q | wc -l)
  local volumes=$(docker volume ls -q | wc -l)
  local networks=$(docker network ls -q | wc -l)

  echo "$running|$containers_stopped|$images|$volumes|$networks"
}

# --- NEW HEADER LAYOUT ---
show_header() {
  clear
  local width=$(get_width)

  # 1. Draw Top Border
  echo -e "${BLUE}${BOX_TL}$(printf '%*s' $((width - 2)) '' | tr ' ' "${BOX_H}")${BOX_TR}${NC}"

  # 2. Draw Title
  local title="🐳 DOCKER MANAGER UTILITY"
  # Calculate padding to center title
  local title_len=${#title}
  # Adjust length calculation for emoji (counts as 2 visually usually)
  local visual_len=$((title_len + 1))
  local pad_left=$(((width - visual_len) / 2))
  local pad_right=$((width - pad_left - visual_len - 2)) # -2 for borders

  printf "${BLUE}${BOX_V}${NC}%*s${BOLD}%s${NC}%*s${BLUE}${BOX_V}${NC}\n" \
    "$pad_left" "" "$title" "$pad_right" ""

  # 3. Draw Divider
  echo -e "${BLUE}${BOX_VR}$(printf '%*s' $((width - 2)) '' | tr ' ' "${BOX_H}")${BOX_VL}${NC}"

  # 4. Draw Stats (2-Row Layout)
  local stats=$(get_docker_stats)

  if [ "$stats" == "ERR" ]; then
    local err_msg="${RED}● DOCKER DAEMON IS NOT RUNNING${NC}"
    local err_len=28 # Approx visual length
    local pad=$(((width - err_len) / 2))
    printf "${BLUE}${BOX_V}${NC}%*s%b%*s${BLUE}${BOX_V}${NC}\n" "$pad" "" "$err_msg" "$((width - pad - err_len - 5))" ""
  else
    IFS='|' read -r running stopped images volumes networks <<<"$stats"

    # Row A: Container Status
    local row_a="${GREEN}● Active Containers: ${BOLD}${running}${NC}    ${YELLOW}○ Stopped Containers: ${BOLD}${stopped}${NC}"
    # Strip colors to calculate visual length for centering
    local clean_a="● Active Containers: ${running}    ○ Stopped Containers: ${stopped}"
    local len_a=${#clean_a}
    local pad_a=$(((width - len_a) / 2))

    # Row B: Inventory
    local row_b="${CYAN}◆ Images: ${BOLD}${images}${NC}    ${MAGENTA}▣ Volumes: ${BOLD}${volumes}${NC}    ${BLUE}⬢ Networks: ${BOLD}${networks}${NC}"
    local clean_b="◆ Images: ${images}    ▣ Volumes: ${volumes}    ⬢ Networks: ${networks}"
    local len_b=${#clean_b}
    local pad_b=$(((width - len_b) / 2))

    # Print Row A
    printf "${BLUE}${BOX_V}${NC}%*s%b%*s${BLUE}${BOX_V}${NC}\n" \
      "$((pad_a))" "" "$row_a" "$((width - pad_a - len_a - 2))" ""

    # Print Row B
    printf "${BLUE}${BOX_V}${NC}%*s%b%*s${BLUE}${BOX_V}${NC}\n" \
      "$((pad_b))" "" "$row_b" "$((width - pad_b - len_b - 2))" ""
  fi

  # 5. Draw Bottom Border
  echo -e "${BLUE}${BOX_BL}$(printf '%*s' $((width - 2)) '' | tr ' ' "${BOX_H}")${BOX_BR}${NC}"
  echo ""
}

show_usage() {
  echo -e "\n${CYAN}${BOLD}📊 DISK USAGE BREAKDOWN${NC}"
  echo -e "${DIM}$(draw_line '─')${NC}"
  docker system df
  echo -e "${DIM}$(draw_line '─')${NC}"
}

show_menu() {
  show_header

  echo -e "${CYAN}${BOLD}╭─ INSPECT${NC}"
  echo -e "${CYAN}│${NC}"
  echo -e "${CYAN}├─${NC} ${DIM}[v1]${NC} 📦 List All Containers ${DIM}(with details)${NC}"
  echo -e "${CYAN}├─${NC} ${DIM}[v2]${NC} 🖼️  List All Images ${DIM}(sorted by size)${NC}"
  echo -e "${CYAN}├─${NC} ${DIM}[v3]${NC} 💾 List All Volumes ${DIM}(with mount points)${NC}"
  echo -e "${CYAN}├─${NC} ${DIM}[v4]${NC} 🌐 List All Networks"
  echo -e "${CYAN}╰─${NC} ${DIM}[v5]${NC} 📊 Show Disk Usage ${DIM}(detailed)${NC}"

  echo -e "\n${GREEN}${BOLD}╭─ SAFE CLEANUP${NC}"
  echo -e "${GREEN}│${NC}"
  echo -e "${GREEN}├─${NC} ${DIM}[1]${NC} 🧹 Quick Clean ${DIM}(cache + stopped containers)${NC}"
  echo -e "${GREEN}╰─${NC} ${DIM}[2]${NC} 🗑️  Image Clean ${DIM}(+ unused images)${NC}"

  echo -e "\n${YELLOW}${BOLD}╭─ ADVANCED CLEANUP${NC}"
  echo -e "${YELLOW}│${NC}"
  echo -e "${YELLOW}├─${NC} ${DIM}[3]${NC} 💾 Prune Volumes ${DIM}(dangling only)${NC}"
  echo -e "${YELLOW}╰─${NC} ${DIM}[4]${NC} 🌐 Prune Networks ${DIM}(unused)${NC}"

  echo -e "\n${RED}${BOLD}╭─ DANGER ZONE${NC}"
  echo -e "${RED}│${NC}"
  echo -e "${RED}╰─${NC} ${DIM}[99]${NC} ☢️  NUCLEAR OPTION ${DIM}(delete EVERYTHING unused)${NC}"

  echo -e "\n${MAGENTA}╭─ OTHER${NC}"
  echo -e "${MAGENTA}├─${NC} ${DIM}[r]${NC} 🔄 Refresh Dashboard"
  echo -e "${MAGENTA}╰─${NC} ${DIM}[q]${NC} 👋 Quit"

  echo -e "\n${DIM}$(draw_line '─')${NC}"
  read -p "$(echo -e ${BOLD}Select option:${NC}) " choice
}

# Main loop
while true; do
  show_menu

  case $choice in
  v1)
    echo -e "\n${CYAN}${BOLD}📦 ALL CONTAINERS${NC}"
    echo -e "${DIM}$(draw_line '─')${NC}"
    docker ps -a --format "table {{.ID}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}\t{{.Names}}" |
      awk 'NR==1 {print "\033[1m" $0 "\033[0m"} NR>1 {print}'
    pause
    ;;

  v2)
    echo -e "\n${CYAN}${BOLD}🖼️  ALL IMAGES (by size)${NC}"
    echo -e "${DIM}$(draw_line '─')${NC}"
    docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.CreatedSince}}\t{{.Size}}" |
      (
        read -r header
        echo -e "\033[1m$header\033[0m"
        sort -h -k 5
      )
    pause
    ;;

  v3)
    echo -e "\n${CYAN}${BOLD}💾 ALL VOLUMES${NC}"
    echo -e "${DIM}$(draw_line '─')${NC}"
    docker volume ls --format "table {{.Name}}\t{{.Driver}}\t{{.Mountpoint}}"
    pause
    ;;

  v4)
    echo -e "\n${CYAN}${BOLD}🌐 ALL NETWORKS${NC}"
    echo -e "${DIM}$(draw_line '─')${NC}"
    docker network ls --format "table {{.ID}}\t{{.Name}}\t{{.Driver}}\t{{.Scope}}"
    pause
    ;;

  v5)
    show_usage
    pause
    ;;

  1)
    echo -e "\n${GREEN}${BOLD}🧹 Running Quick Clean...${NC}"
    docker builder prune --all --force &&
      docker system prune --force
    echo -e "\n${GREEN}✓ Quick clean completed${NC}"
    show_usage
    pause
    ;;

  2)
    echo -e "\n${GREEN}${BOLD}🗑️  Running Image Clean...${NC}"
    docker builder prune --all --force &&
      docker system prune --all --force
    echo -e "\n${GREEN}✓ Image clean completed${NC}"
    show_usage
    pause
    ;;

  3)
    if confirm_action "This will delete all dangling volumes"; then
      echo -e "\n${YELLOW}${BOLD}💾 Pruning volumes...${NC}"
      docker volume prune -f
      echo -e "\n${GREEN}✓ Volume prune completed${NC}"
      show_usage
    else
      echo -e "${DIM}Cancelled.${NC}"
    fi
    pause
    ;;

  4)
    echo -e "\n${YELLOW}${BOLD}🌐 Pruning networks...${NC}"
    docker network prune -f
    echo -e "\n${GREEN}✓ Network prune completed${NC}"
    pause
    ;;

  99)
    echo -e "\n${RED}${BOLD}☢️  NUCLEAR OPTION${NC}"
    echo -e "${RED}This will DELETE:${NC}"
    echo -e "  • All stopped containers"
    echo -e "  • All unused images"
    echo -e "  • All unused volumes"
    echo -e "  • All unused networks"
    echo -e "  • All build cache"

    if confirm_action "Proceed with nuclear cleanup?"; then
      echo -e "\n${RED}${BOLD}💣 Initiating system purge...${NC}"
      docker system prune --all --volumes --force
      echo -e "\n${RED}✓ System nuked. All unused resources removed.${NC}"
      show_usage
    else
      echo -e "${DIM}Cancelled. System safe.${NC}"
    fi
    pause
    ;;

  r | R)
    continue
    ;;

  q | Q)
    clear
    echo -e "\n${GREEN}${BOLD}👋 Thanks for using Docker Manager!${NC}\n"
    exit 0
    ;;

  *)
    echo -e "\n${RED}❌ Invalid option '${choice}'. Please try again.${NC}"
    sleep 1.5
    ;;
  esac
done
