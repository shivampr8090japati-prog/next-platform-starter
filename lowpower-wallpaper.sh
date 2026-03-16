#!/bin/bash
#
# LowPower Wallpaper Setter for Linux
# A lightweight, energy-efficient wallpaper management tool
#

set -e

# Configuration
WALLPAPER_DIR="${WALLPAPER_DIR:-$HOME/Pictures/Wallpapers}"
CURRENT_WALLPAPER="$HOME/.config/lowpower-wallpaper/current"
CONFIG_FILE="$HOME/.config/lowpower-wallpaper/config"
INTERVAL_DEFAULT=300  # 5 minutes in seconds

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

# Create necessary directories
init_dirs() {
    mkdir -p "$(dirname "$CURRENT_WALLPAPER")"
    mkdir -p "$WALLPAPER_DIR"
}

# Detect available display server
detect_display_server() {
    if [ -n "$WAYLAND_DISPLAY" ]; then
        echo "wayland"
    elif [ -n "$DISPLAY" ]; then
        echo "x11"
    else
        echo "none"
    fi
}

# Set wallpaper based on display server
set_wallpaper() {
    local image_path="$1"
    local server=$(detect_display_server)
    
    if [ ! -f "$image_path" ]; then
        error "Image not found: $image_path"
    fi
    
    case $server in
        x11)
            set_x11_wallpaper "$image_path"
            ;;
        wayland)
            set_wayland_wallpaper "$image_path"
            ;;
        *)
            warn "No display server detected. Saving wallpaper path only."
            ;;
    esac
    
    # Save current wallpaper path
    echo "$image_path" > "$CURRENT_WALLPAPER"
    success "Wallpaper set: $image_path"
}

# X11 wallpaper setting (tries multiple tools, prefers lightweight ones)
set_x11_wallpaper() {
    local image_path="$1"
    
    # Try feh (lightweight)
    if command -v feh &> /dev/null; then
        log "Using feh to set wallpaper"
        feh --bg-scale "$image_path"
        return 0
    fi
    
    # Try nitrogen
    if command -v nitrogen &> /dev/null; then
        log "Using nitrogen to set wallpaper"
        nitrogen --set-scaled "$image_path"
        return 0
    fi
    
    # Try hsetroot
    if command -v hsetroot &> /dev/null; then
        log "Using hsetroot to set wallpaper"
        hsetroot -fill "$image_path"
        return 0
    fi
    
    # Try gsettings (GNOME)
    if command -v gsettings &> /dev/null; then
        log "Using gsettings to set wallpaper"
        gsettings set org.gnome.desktop.background picture-uri "file://$image_path"
        gsettings set org.gnome.desktop.background picture-options "scaled"
        return 0
    fi
    
    warn "No compatible X11 wallpaper tool found. Install feh (recommended), nitrogen, or hsetroot."
    return 1
}

# Wayland wallpaper setting
set_wayland_wallpaper() {
    local image_path="$1"
    
    # Try swaybg (for Sway)
    if command -v swaybg &> /dev/null; then
        log "Using swaybg to set wallpaper"
        swaybg -i "$image_path" &
        disown
        return 0
    fi
    
    # Try kanshi
    if command -v kanshi &> /dev/null; then
        log "Wayland detected with kanshi. Manual configuration required."
        warn "kanshi requires configuration file. Please configure manually."
        return 1
    fi
    
    # Try gsettings (GNOME on Wayland)
    if command -v gsettings &> /dev/null; then
        log "Using gsettings to set wallpaper (GNOME/Wayland)"
        gsettings set org.gnome.desktop.background picture-uri "file://$image_path"
        gsettings set org.gnome.desktop.background picture-options "scaled"
        return 0
    fi
    
    warn "No compatible Wayland wallpaper tool found. Install swaybg for Sway or use GNOME settings."
    return 1
}

# Get random wallpaper from directory
get_random_wallpaper() {
    local dir="${1:-$WALLPAPER_DIR}"
    
    if [ ! -d "$dir" ]; then
        error "Wallpaper directory not found: $dir"
    fi
    
    # Find image files (common formats)
    local images=()
    while IFS= read -r -d '' file; do
        images+=("$file")
    done < <(find "$dir" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.bmp" \) -print0 2>/dev/null)
    
    if [ ${#images[@]} -eq 0 ]; then
        error "No images found in $dir"
    fi
    
    # Select random image
    local random_index=$((RANDOM % ${#images[@]}))
    echo "${images[$random_index]}"
}

# Set random wallpaper
set_random() {
    local image=$(get_random_wallpaper "$1")
    set_wallpaper "$image"
}

# List available wallpapers
list_wallpapers() {
    local dir="${1:-$WALLPAPER_DIR}"
    
    if [ ! -d "$dir" ]; then
        error "Wallpaper directory not found: $dir"
    fi
    
    log "Available wallpapers in $dir:"
    find "$dir" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.bmp" \) | sort
}

# Show current wallpaper
show_current() {
    if [ -f "$CURRENT_WALLPAPER" ]; then
        local current=$(cat "$CURRENT_WALLPAPER")
        if [ -f "$current" ]; then
            success "Current wallpaper: $current"
        else
            warn "Wallpaper file not found: $current"
        fi
    else
        warn "No current wallpaper recorded"
    fi
}

# Daemon mode for automatic wallpaper rotation
daemon_mode() {
    local interval="${1:-$INTERVAL_DEFAULT}"
    
    log "Starting lowpower wallpaper daemon (interval: ${interval}s)"
    log "Press Ctrl+C to stop"
    
    while true; do
        sleep "$interval"
        set_random
    done
}

# Show help
show_help() {
    cat << EOF
LowPower Wallpaper Setter for Linux

Usage: $(basename "$0") [COMMAND] [OPTIONS]

Commands:
    set <image>     Set specific image as wallpaper
    random [dir]    Set random wallpaper from directory
    list [dir]      List available wallpapers
    current         Show current wallpaper
    daemon [sec]    Run in daemon mode with auto-rotation
    help            Show this help message

Options:
    -d, --dir       Set custom wallpaper directory
    -i, --interval  Set rotation interval for daemon mode (default: 300s)

Environment Variables:
    WALLPAPER_DIR   Default wallpaper directory (default: ~/Pictures/Wallpapers)

Examples:
    $(basename "$0") set /path/to/image.jpg
    $(basename "$0") random
    $(basename "$0") random ~/My/Wallpapers
    $(basename "$0") daemon 600
    $(basename "$0") list

Supported Tools:
    X11:    feh (recommended), nitrogen, hsetroot, gsettings
    Wayland: swaybg, gsettings (GNOME)

EOF
}

# Main entry point
main() {
    init_dirs
    
    case "${1:-help}" in
        set)
            if [ -z "$2" ]; then
                error "Please specify an image path"
            fi
            set_wallpaper "$2"
            ;;
        random)
            set_random "$2"
            ;;
        list)
            list_wallpapers "$2"
            ;;
        current|show)
            show_current
            ;;
        daemon|auto)
            daemon_mode "${2:-$INTERVAL_DEFAULT}"
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            error "Unknown command: $1. Use 'help' for usage information."
            ;;
    esac
}

main "$@"
