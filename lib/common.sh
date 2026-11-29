#Shared settings for scripts

#Requirement checks (for running the program)

if [ "${BASH_VERSINFO[0]}" -lt 4 ]; then
	echo "Need bash 4 or newer. Current bash version: $BASH_VERSION."
	exit 1
fi

command -v curl >/dev/null || { echo "curl not installed, see README"; exit 1; }
command -v jq >/dev/null || { echo "jq not installed, see README"; exit 1; }
