# Environment Variables
if status is-interactive
    set -gx EDITOR nvim
    set -gx PATH /opt/homebrew/bin $PATH
    set -gx DOCKER_HOST 'unix:///var/folders/3n/g9fncj795lz9_k34sfr18m_h0000gn/T/podman/podman-machine-default-api.sock'
    set -gx fish_key_bindings fish_vi_key_bindings
    # https://github.com/eza-community/eza?tab=readme-ov-file
    set -gx EZA_STANDARD_OPTIONS --group-directories-first --icons --git --long --header --color=auto --hyperlink --smart-group --git-repos --no-user --modified --time-style=long-iso
    eval "$(/opt/homebrew/bin/brew shellenv)"

    # Load environment variables from a global .env file
    # cat ~/.env.global >/tmp/myenvfile && loadenv /tmp/myenvfile
    loadenv "$HOME/.env.global"

    # Initialize shell tools (only if they exist)
    if type -q atuin
        atuin init fish | source # Shell history
    end

    if type -q zoxide
        zoxide init fish | source # Smart directory jumping
    end

    # Jira shortcuts reminder
    echo ""
    echo "Jira (acli) reminders:"
    echo "  jit  → create Task    jib  → create Bug    jis  → create Story"
    echo "  jitp → create subtask (with parent)"
    echo "  jiass <ISSUE> → assign to me    jimy → list my issues"
    echo ""

    # Direnv Setup (moved inside interactive check)
    # if type -q direnv
    #     direnv hook fish | source
    #     # Direnv behavior configuration
    #     set -g direnv_fish_mode eval_on_arrow
    # end
end

# Function to create a new note with a simple template
function quicknote --description "Create a new note with frontmatter"
    set -l note_name ""
    set -l tags ""

    # Parse arguments
    for arg in $argv
        if string match -q "#*" $arg
            set -l tag (string sub -s 2 $arg)
            if test -n "$tags"
                set tags "$tags, $tag"
            else
                set tags "$tag"
            end
        else if test -z "$note_name"
            set note_name $arg
        end
    end

    # Default to timestamp-based name if no name provided
    if test -z "$note_name"
        set note_name (date +"%Y%m%d-%H%M%S")
    end

    set -l timestamp (date +"%Y-%m-%d")
    set -l time (date +"%H:%M")

    set -l template_file ~/.config/fish/note_template.md

    if not test -f $template_file
        echo "---
title: {{TITLE}}
date: {{DATE}}
time: {{TIME}}
tags: [{{TAGS}}]
---

# {{TITLE}}
" >$template_file
    end

    cd ~/_/notes && nvim -c "0r $template_file | %s/{{DATE}}/$timestamp/g | %s/{{TIME}}/$time/g | %s/{{TITLE}}/$note_name/g | %s/{{TAGS}}/$tags/g | normal! gg2jA" $note_name.md
end

# Shell Variables
set -x STOW_DIR ~/_/dotfiles
# set -gx FUELIX_KEY (op read op://iqou5ut7nmb4rwplbb4d6duh3u/rwi4fscs2fp7kc5tmlsk6rijh4/api_key)
# set -U nvm_default_version v22.20.0

# echo (op read "op://private/atuin/username")
#

# not needed when using https://github.com/berk-karaal/loadenv.fish

# Key Bindings
set fzf_directory_opts --bind "ctrl-o:execute($EDITOR {} &> /dev/tty)"

# Shell Integrations
# Source atuin environment first
# if test -f ~/.atuin/bin/env.fish
#     source ~/.atuin/bin/env.fish
# end

# Core Command Abbreviations
# NOTE: Using abbr instead of aliases since aliases can break some scripts that rely on exact command names
abbr --add -g cd z
abbr --add -g v nvim
abbr --add -g vi nvim
abbr --add -g vim nvim
abbr --add -g v. nvim .
abbr --add -g :q exit
# abbr --add -g x exit
abbr --add -g g lazygit
abbr --add -g nd npm run dev

abbr --add -g b bat
abbr --add -g d lazydocker
abbr --add -g p posting

# OpenCoce
abbr --add -g oc opencode
abbr --add -g occ --set-cursor "opencode run \"%\""

abbr --add -g o "open ."

abbr --add -g nc "z nvim && nvim"
abbr --add -g fc "z ~/.config/fish && nvim config.fish"

# Gcloud
abbr --add -g gcp --set-cursor "gcloud config set project \"%\""
abbr --add -g gca --set-cursor "gcloud config set account \"%\""

# Yarn/NPM
abbr --add -g nd "npm run dev"
abbr --add -g ni "npm install"
abbr --add -g nr "npm run"

# Docker shortcuts
abbr --add -g dcu "docker compose up"
abbr --add -g dcd "docker compose down"
abbr --add -g dcb "docker compose build"
abbr --add -g dcl "docker compose logs"

# Task Management Aliases
abbr --add -g tt taskwarrior-tui
abbr --add -g tta task add
abbr --add -g ttl task list
abbr --add -g ttc task complete
abbr --add -g ttd task done
abbr --add -g ttu task undo
# abbr --add -g tt taskwarrior-tui

# Jira / acli Shortcuts
set -l JIRA_PROJECT AI
set -l JIRA_ASSIGNEE "henrique.zambonin@telus.com"
set -l JIRA_LABEL AgenticHub

abbr --add -g jit --set-cursor "acli jira workitem create --project \"$JIRA_PROJECT\" --type \"Task\" --assignee \"$JIRA_ASSIGNEE\" --label \"$JIRA_LABEL\" --summary \"%\""
abbr --add -g jib --set-cursor "acli jira workitem create --project \"$JIRA_PROJECT\" --type \"Bug\" --assignee \"$JIRA_ASSIGNEE\" --label \"$JIRA_LABEL\" --summary \"%\""
abbr --add -g jis --set-cursor "acli jira workitem create --project \"$JIRA_PROJECT\" --type \"Story\" --assignee \"$JIRA_ASSIGNEE\" --label \"$JIRA_LABEL\" --summary \"%\""

# Create with editor (nvim)
abbr --add -g jite "acli jira workitem create --project \"$JIRA_PROJECT\" --type \"Task\" --assignee \"$JIRA_ASSIGNEE\" --label \"$JIRA_LABEL\" --editor"
abbr --add -g jibe "acli jira workitem create --project \"$JIRA_PROJECT\" --type \"Bug\" --assignee \"$JIRA_ASSIGNEE\" --label \"$JIRA_LABEL\" --editor"
abbr --add -g jise "acli jira workitem create --project \"$JIRA_PROJECT\" --type \"Story\" --assignee \"$JIRA_ASSIGNEE\" --label \"$JIRA_LABEL\" --editor"

# Assign an existing issue to yourself
abbr --add -g jiass --set-cursor "acli jira workitem update --issue \"%\" --assignee \"$JIRA_ASSIGNEE\""

# List issues assigned to you
abbr --add -g jimy "acli jira workitem search --jql \"project = $JIRA_PROJECT AND assignee = '$JIRA_ASSIGNEE' AND statusCategory != Done\""

# Create with parent (subtask)
abbr --add -g jitp --set-cursor "acli jira workitem create --project \"$JIRA_PROJECT\" --type \"Task\" --assignee \"$JIRA_ASSIGNEE\" --label \"$JIRA_LABEL\" --parent \"%\" --summary \"\""

# Better Alternatives
abbr --add -g cd z # zoxide for better directory navigation
abbr --add -g cat bat # bat for enhanced file viewing
abbr --add -g find fd # fd for improved file searching
abbr --add -g grep rg # ripgrep for faster searching

# Quick Notes
# abbr --add -g n --set-cursor "cd ~/_/notes && nvim \"%\".md"
abbr --add -g n --set-cursor "quicknote \"%\" #inbox"

# Moving Directories
abbr --add -g .. "cd .."
abbr --add -g ... "cd ../.."
abbr --add -g .... "cd ../../.."
abbr --add -g ..... "cd ../../../.."
abbr --add -g ...... "cd ../../../../.."

# Safety Features
# Move files to trash instead of deleting them (requires `brew install trash`)
if type -q trash
    abbr --add -g rm trash
end

# bun
# set --export BUN_INSTALL "$HOME/.bun"
# set --export PATH $BUN_INSTALL/bin $PATH

# alias claude="/Users/zambo/.claude/local/claude"
# function claude
#     /Users/zambo/.claude/local/claude $argv
# end

# pnpm
set -gx PNPM_HOME /Users/henriquerodrigues/Library/pnpm
if not string match -q -- $PNPM_HOME $PATH
    set -gx PATH "$PNPM_HOME" $PATH
end
# pnpm end

set -gx XDG_CONFIG_HOME "$HOME/.config"
set -x ZEPHYR_SDK_INSTALL_DIR ~/zephyr-sdk-0.16.8

# Local and private variables. E.g. API keys, secrets, etc.
# if test -f ~/.config/fish/config.local.fish
#     source ~/.config/fish/config.local.fish
# end

# Load cht.sh completions manually since fish has issues with dots in completion filenames
# source ~/.config/fish/completions/cheat_sh.fish
export PATH="$HOME/.local/bin:$PATH"

# Auto load direnv
# direnv hook fish | source

# gh token for npm
set -gx NPM_TOKEN (gh auth token)

if command -v rbenv >/dev/null
    rbenv init - fish | source
end
