# Sourced from ~/.bashrc, which isn't tracked by this repo, so on a new
# machine add this line to the end of ~/.bashrc once:
#
#   [ -f ~/.config/bash/prompt.sh ] && . ~/.config/bash/prompt.sh
#
# It loads this file into the current shell if it exists (the -f test keeps
# a missing file from printing an error in every new terminal).
#
# Fedora's bash-color-prompt package (/etc/profile.d/bash-color-prompt.sh)
# builds PS1 from PROMPT_* variables and expands them at every prompt, so
# setting them after /etc/bashrc has run is enough. Only user@host:path is
# recoloured: Alacritty's palette is left alone, so other green output
# (git diff, ls, test results) stays green.

# #da7333 — the Catppuccin-orange accent of the sway focused border.
PROMPT_COLOR='38;2;218;115;51'
