# Use fish, except for `-c` commands and shells opened from fish.
if [[ $- == *i* && -z $BASH_EXECUTION_STRING$ZSH_EXECUTION_STRING && $(ps -o comm= -p "$PPID") != *fish ]]; then
	fish=$(~/.local/bin/mise --cd ~ which fish) && exec "$fish"
fi
