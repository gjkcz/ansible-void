# Flatpak desktop file integration
if [ -d /var/lib/flatpak/exports/share ]; then
    XDG_DATA_DIRS="/var/lib/flatpak/exports/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
fi

if [ -d "$HOME/.local/share/flatpak/exports/share" ]; then
    XDG_DATA_DIRS="$HOME/.local/share/flatpak/exports/share:$XDG_DATA_DIRS"
fi

export XDG_DATA_DIRS
