alias k='kubectl'
alias m='multipass'
#source <(kubectl completion bash)
#source <(kubectl completion zsh)

alias kenv='kubectx'
alias gerrit-push='git push origin HEAD:refs/for/`git branch --show-current`'
alias diff-normalizer='docker run -it -v `pwd`:/tmp/repo docker-dev-kaas-virtual.mcp.mirantis.com/services/diff-exporter:0.0.1.dev92-alpine3.20.6-20250416174021 diff-normalize --path /tmp/repo'

lssh() {
    if [ -z "$1" ]; then
        echo "Usage: lssh <user@host>"
        return 1
    fi

    mkdir -p "$HOME/workspace/ssh_output_logs"

    local target="$1"
    local safe_host="${target//[^a-zA-Z0-9]/_}"
    local logfile="$HOME/workspace/ssh_output_logs/${safe_host}_$(date +%Y-%m-%d_%H-%M-%S).log"

    if [ -n "$TMUX" ]; then
        echo "--- Session logging started to $logfile ---"
        /usr/bin/ssh -o PubkeyAuthentication=no "$target" | tee -a "$logfile"
        return
    fi

    local session_name="ssh_${safe_host}_$$"

    # Keep session alive briefly if ssh exits immediately so you can see any error
    if ! tmux new-session -d -s "$session_name" \
        "echo '--- Session logging started to $logfile ---'; /usr/bin/ssh -o PubkeyAuthentication=no '$target' | tee -a '$logfile'; echo '--- SSH exited ---'; sleep 5"; then
        echo "Failed to start tmux session '$session_name'" >&2
        return 1
    fi

    tmux set-option -t "$session_name" status-style "bg=red,fg=white,bold"
    tmux set-option -t "$session_name" status-left "#[bg=red,fg=white,bold] REMOTE: $target #[default]"
    tmux set-option -t "$session_name" pane-border-style "fg=red"
    tmux set-option -t "$session_name" pane-active-border-style "fg=brightred"

    tmux attach-session -t "$session_name"
}

