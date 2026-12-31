# Tab completion for the launcher's command mode, from zsh's own completion
# system: zsh -f complete.zsh <line up to the cursor>
# It types the line into a zsh on a pseudo-terminal, presses Tab and records
# what gets passed to compadd. Prints one candidate per line, tab-separated:
# the part of the line it replaces, the replacement, and what follows it.

if [[ $1 == --setup ]]; then
    # --- inside the pseudo-terminal ---
    PROMPT= RPROMPT=
    # NixOS adds these in /etc/zshrc, which -f skips
    for profile in ${=NIX_PROFILES}; do
        fpath+=($profile/share/zsh/site-functions $profile/share/zsh/$ZSH_VERSION/functions $profile/share/zsh/vendor-completions)
    done
    autoload -Uz compinit
    compinit -i -d ${XDG_CACHE_HOME:-$HOME/.cache}/quickshell-zcompdump
    setopt globdots no_case_glob

    compadd() {
        # calls that only fill arrays or test for matches are not candidates
        if [[ ${@[1,(i)(-|--)]} == *-(O|A|D)* ]]; then
            builtin compadd "$@"
            return
        fi

        local -a hits apre hpre asuf hsuf isfile quoted
        zparseopts -E -a discard P:=apre p:=hpre S:=asuf s:=hsuf f=isfile Q=quoted 2>/dev/null
        builtin compadd -A hits "$@"
        local ret=$?
        (( $#hits )) || return ret

        local typed=$QIPREFIX$IPREFIX$PREFIX hit word tail
        for hit in $hits; do
            (( $#quoted )) || hit=${(q)hit}
            word=$QIPREFIX$IPREFIX${apre[2]}${hpre[2]}$hit${hsuf[2]}${asuf[2]}
            tail=' '
            if (( $#isfile )) && [[ -d ${(Q)~word} ]]; then
                tail=/
            elif [[ -n ${asuf[2]} ]]; then
                tail=
            fi
            print -r -- "$typed"$'\t'"$word"$'\t'"$tail" >>$CAPTURE
        done
        return ret
    }

    finish() { print -r -- __done__; }
    capture() {
        compprefuncs=()
        comppostfuncs=(finish)
        zle expand-or-complete
    }
    zle -N capture
    bindkey '^I' capture
    print -r -- __ready__
    return
fi

zmodload zsh/zpty || exit 1
export CAPTURE=$(mktemp) || exit 1
trap 'rm -f $CAPTURE' EXIT

zpty shell zsh -f -i
zpty -w shell "source ${(q)0:A} --setup"
zpty -r -m shell output $'*\n__ready__*' || exit 1
zpty -n -w shell "$1"$'\t'
zpty -r -m shell output '*__done__*'
zpty -d shell

# the same candidate can come from several completers
typeset -U lines
lines=(${(f)"$(<$CAPTURE)"})
print -rl -- ${lines[1,200]}
