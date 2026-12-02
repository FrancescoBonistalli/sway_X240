# Sourced from ~/.bashrc, which isn't tracked by this repo, so on a new
# machine add this line to the end of ~/.bashrc once:
#
#   [ -f ~/.config/bash/prompt.sh ] && . ~/.config/bash/prompt.sh
#
# It loads this file into the current shell if it exists (the -f test keeps
# a missing file from printing an error in every new terminal).
#
# Two-line prompt: orange user@host:path, then "> " on its own line for the
# command. PS1 is set here in full rather than through Fedora's
# bash-color-prompt PROMPT_* variables, because that package always ends the
# prompt with "$" and has no way to add the line break. Don't also set PS1 in
# ~/.bashrc: this file is sourced last, so it would win anyway. Only
# user@host:path is recoloured: Alacritty's palette is left alone, so other
# green output (git diff, ls, test results) stays green.

# #da7333 — the Catppuccin-orange accent of the sway focused border.
PROMPT_COLOR='38;2;218;115;51'

# 1 = bold, as in Fedora's default prompt
PS1='\[\e[1;'"$PROMPT_COLOR"'m\]\u@\h\[\e[0m\]:\[\e[1;'"$PROMPT_COLOR"'m\]\w\[\e[0m\]\n> '
