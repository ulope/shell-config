# Largely based on oh-my-zsh:themes/dstufft

function vcs_char {
    [ ! -z (../)#.git(N:a:h) ] && echo '±' && return
    [ ! -z (../)#.hg(N:a:h) ] && echo 'Hg' && return
    echo '○'
}

function virtualenv_info {
    local venv=$VIRTUAL_ENV
    # Fall back to detecting an unactivated uv-managed .venv in the current
    # directory or one of its parents (uv marks its venvs in pyvenv.cfg).
    if [ -z "$venv" ]; then
        local dir=$PWD
        while [ -n "$dir" ]; do
            if [ -f "$dir/.venv/pyvenv.cfg" ] && grep -q "^uv = " "$dir/.venv/pyvenv.cfg" 2> /dev/null; then
                venv="$dir/.venv"
                break
            fi
            [ "$dir" = "/" ] && break
            dir=${dir:h}
        done
    fi
    if [ ! -z "$venv" ]; then
        # uv's default venv name is the uninformative ".venv"; show the
        # containing project directory name instead.
        local name=${venv:t}
        [ "$name" = ".venv" ] && name=${venv:h:t}
        echo -n " ⊙ %{$fg[cyan]%}"$name
        if [ -e $venv/lib ]; then
            echo -n "%{$reset_color%}@%{$FG[141]%}"$(echo ${venv}/lib/python* | sed -e "s#.*/lib/python##")
        fi
        if [ -e $venv/lib_pypy ]; then
            echo -n "%{$reset_color%}@%{$FG[141]%}pypy"$(basename ${venv}/lib-python/*)
        fi
        echo "%{$reset_color%}"
    fi
}

function version_info {
    VERSION_1=$([ ! -z (../)#.bumpversion*.cfg(NY1:a) ] && grep -q "bumpversion" (../)#.bumpversion*.cfg(NY1:a) && git describe --tags --always 2> /dev/null)
    VERSION_2=$([ ! -z (../)#setup.cfg(N:a) ] && grep -q "bumpversion" (../)#setup.cfg(N:a) && git describe --tags --always 2> /dev/null)
    [ ! -z $VERSION_1 ] && echo "%{$FG[202]%} ${VERSION_1}%{$reset_color%}"
    [ ! -z $VERSION_2 ] && echo "%{$FG[202]%} ${VERSION_2}%{$reset_color%}"
}

function task_todos {
    if ( ! (( $+commands[task] )) || [[ ! -d ~/.config/task ]] ); then
        return 1
    fi
    TASK_CONTEXT=$(task rc.gc=off _get rc.context 2> /dev/null)
    TASK_COUNT_RDY=$(task rc.gc=off +READY count 2> /dev/null)
    TASK_COUNT_DUE=$(task rc.gc=off +READY +DUE count 2> /dev/null)
    TASK_COUNT_OVRDUE=$(task rc.gc=off +READY due.before:today count 2> /dev/null)
    COLOR="027"
    if [[ $TASK_COUNT_OVRDUE -gt 0 ]]; then 
        COLOR="196"
    elif [[ $TASK_COUNT_DUE -gt 0 ]]; then
        COLOR="208"
    fi
    CONTEXT_MARKER=""
    if [[ ! -z $TASK_CONTEXT ]]; then
        CONTEXT_MARKER=" </>"
    fi
    [ $(($TASK_COUNT_RDY + $TASK_COUNT_DUE + $TASK_COUNT_OVRDUE)) -gt 0 ] && echo "%{$FG[$COLOR]%} ->> ${TASK_COUNT_RDY}·${TASK_COUNT_DUE}·${TASK_COUNT_OVRDUE}${CONTEXT_MARKER}%{$reset_color%}"
}

PROMPT='
%{$fg[magenta]%}%n%{$reset_color%}@%{$fg[yellow]%}%m%{$reset_color%}$(task_todos) %{$fg_bold[green]%}${${PWD/#$HOME/~}/Library\/CloudStorage\/Dropbox\/devel\//devel/}%{$reset_color%}$(git_super_status)$(version_info)$(virtualenv_info)
%{$(iterm2_prompt_mark)%}$(vcs_char) '

RPROMPT=""

ZSH_THEME_GIT_PROMPT_PREFIX=" "
ZSH_THEME_GIT_PROMPT_BRANCH="%{$fg[magenta]%}"
ZSH_THEME_GIT_PROMPT_SUFFIX="%{$reset_color%}"
