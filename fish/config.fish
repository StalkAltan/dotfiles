source /usr/share/cachyos-fish-config/cachyos-config.fish

fish_add_path ~/.local/bin

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end
~/.local/bin/mise activate fish | source

if test -z "$DISPLAY" -a "$XDG_VTNR" = 1
    exec Hyprland
end

# The next line updates PATH for the Google Cloud SDK.
if [ -f "$HOME/google-cloud-sdk/path.fish.inc" ]; . "$HOME/google-cloud-sdk/path.fish.inc"; end
