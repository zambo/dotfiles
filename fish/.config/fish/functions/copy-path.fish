function copy-path --description "Copy the current path using ~ for the home directory"
    set -l current_path (pwd)

    if test "$current_path" = "$HOME"
        set current_path "~"
    else if string match -q -- "$HOME/*" "$current_path"
        set current_path "~/"(string sub --start (math (string length -- "$HOME") + 2) -- "$current_path")
    end

    printf '%s' "$current_path" | pbcopy
end
