# Justfile for managing basedcount_bot systemd user services

# Interactively choose a recipe to run (default when running 'just' with no args).
default:
    just --choose

# List all available recipes.
ls:
    just --list

# Format this Justfile itself.
just-fmt:
    just --fmt --unstable

# Symlink service and timer files into the systemd user unit directory
symlink-to-user-systemd:
    systemctl --user link \
        {{justfile_directory()}}/systemd_services/basedcount_bot_backup.service \
        {{justfile_directory()}}/systemd_services/basedcount_bot_backup.timer \
        {{justfile_directory()}}/systemd_services/basedcount_bot.service
    systemctl --user daemon-reload
    ls -alF ~/.config/systemd/user

# Remove symlinked service and timer files from the systemd user unit directory
remove-user-systemd:
    @for unit in basedcount_bot.service basedcount_bot_backup.service basedcount_bot_backup.timer; do \
        if [ -e "$HOME/.config/systemd/user/$unit" ] || systemctl --user cat --quiet "$unit" >/dev/null 2>&1; then \
            systemctl --user disable "$unit"; \
        fi; \
    done
    systemctl --user daemon-reload
    ls -alF ~/.config/systemd/user

# Check the status of the main service and backup timer
status:
    systemctl --user status basedcount_bot.service basedcount_bot_backup.timer

# Reload daemon, enable the main service and backup timer, and start them
start-all-services:
    systemctl --user daemon-reload
    systemctl --user enable --now basedcount_bot.service
    systemctl --user enable --now basedcount_bot_backup.timer

# Stop the main service and backup timer
stop-all-services:
    systemctl --user stop basedcount_bot.service
    systemctl --user stop basedcount_bot_backup.timer

# Restart the main service and backup timer
restart-all-services:
    systemctl --user restart basedcount_bot.service
    systemctl --user restart basedcount_bot_backup.timer

# Stop and disable the main service and backup timer from starting on boot
disable-all-services:
    systemctl --user disable --now basedcount_bot.service
    systemctl --user disable --now basedcount_bot_backup.timer
