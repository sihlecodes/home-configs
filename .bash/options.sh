# created: 18 Jan 2024

export CXX="clang++ -Wall -pedantic -lprofiler -fno-omit-frame-pointer -g -O3"
export EDITOR=nvim
export SUDO_EDITOR="$EDITOR"
export BROWSER=chromium
export ANDROID_SDK=$HOME/android-sdk
export ANDROID_SDK_ROOT=$ANDROID_SDK
export DOTNET_ROOT=/snap/dotnet-sdk/current

export TEXLIVE_PATH=/usr/local/texlive/2024/bin/x86_64-linux
export PERSONAL_BIN=$HOME/mybin

ADDITIONAL_PATHS=(
   $PERSONAL_BIN
   $ANDROID_SDK/platform-tools
   $ANDROID_SDK/emulator
   $DOTNET_ROOT
   $TEXLIVE_PATH
   $HOME/go/bin
   $(ruby -r rubygems -e 'puts Gem.user_dir' 2>/dev/null)/bin
)

for extra in ${ADDITIONAL_PATHS[*]}; do
   if [ -d $extra ]; then
      export PATH=$extra:$PATH
   fi
done

shopt -s autocd
shopt -s direxpand
shopt -s checkwinsize
shopt -s expand_aliases
shopt -s globasciiranges globstar dotglob
shopt -s interactive_comments
shopt -s histappend
shopt -s lithist

export PAGER=less
export LESS='-r'
export HISTSIZE=10000
export HISTFILESIZE=10000
export HISTCONTROL=erasedups:ignoreboth:ignoredups

two_part_path() { pwd | awk 'BEGIN{FS="/"; OFS="/"} { print $(NF - 1), $NF }'; }

PS1="\[\e[38;5;105m\]\u@\h\[\e[0m\]:(\[\e[38;5;220m\]\$(two_part_path)\[\e[0m\])\$ "
