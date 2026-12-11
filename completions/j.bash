# Bash completion for j (slurm-j)
# Source this file in ~/.bashrc:
#   source /path/to/slurm-j/completions/j.bash

_slurm_j_complete() {
    local cur prev opts
    COMPREPLY=()
    cur="${COMP_WORDS[COMP_CWORD]}"
    prev="${COMP_WORDS[COMP_CWORD-1]}"
    opts="-q --queue -H --hours -n --limit -a --all -p --paths -W --no-wd -d --detail -l --log -e --stderr -i --interval -N --lines -1 --once -u --user -w --watch --color --no-color -V --version -h --help"

    case "$prev" in
        -H|--hours)
            COMPREPLY=( $(compgen -W "6 12 24 48 72 168" -- "$cur") )
            return 0
            ;;
        -n|--limit)
            COMPREPLY=( $(compgen -W "5 8 10 20 50" -- "$cur") )
            return 0
            ;;
        -w|--watch)
            COMPREPLY=( $(compgen -W "10 15 30 60" -- "$cur") )
            return 0
            ;;
        -i|--interval)
            COMPREPLY=( $(compgen -W "1 2 3 5 10 15" -- "$cur") )
            return 0
            ;;
        -N|--lines)
            COMPREPLY=( $(compgen -W "20 40 80 100 200" -- "$cur") )
            return 0
            ;;
        -d|--detail)
            if command -v squeue >/dev/null 2>&1; then
                local ids
                ids="$(squeue -u "$USER" -h -o '%i' 2>/dev/null || true)"
                COMPREPLY=( $(compgen -W "$ids" -- "$cur") )
            fi
            return 0
            ;;
    esac

    if [[ "$cur" == -* ]]; then
        COMPREPLY=( $(compgen -W "$opts" -- "$cur") )
    elif command -v squeue >/dev/null 2>&1; then
        local ids
        ids="$(squeue -u "$USER" -h -o '%i' 2>/dev/null || true)"
        COMPREPLY=( $(compgen -W "$ids" -- "$cur") )
    fi
}

complete -F _slurm_j_complete j
