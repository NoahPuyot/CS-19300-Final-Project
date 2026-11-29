#!/usr/bin/env bash
#What will go through decks, then find cards that are in all decks that contain cards and the commander a user inputs.

#Runs common.sh and import.sh in this script (RIGHT NOW USEFUL FOR GAINING ACCESS TO import.sh FUNCTIONS)
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/import.sh"

#Can set other max values for fun!
max=10

#Prompts user to ask for a commander (They have to type).
read -r -p "Commander: " commander

#Fixed card (FOR NOW)
card="Goblin Chieftain"

#If nothing was entered, simply end program and give reason why
[ -n "$commander" ] || { echo "No commander given." >&2; exit 1; }

#Get ids of decks (up to max) for specified commander and store in a variable
ids=$(get_decks_ids "$commander" "$max")

#Same trick as before, prints id's to be counted by grep -c . to see how many ids there actually are.
#|| true runs if no deck is found (If grep -c . found zero lines it would instead see it as a success instead of an
#error, resulting in count being 0).
count=$(echo -n "$ids" | grep -c . || true)

#Creates an Associative Array (An array indexed by text rather than index numbers)
declare -A counts

#Goes through variable ids and stores each new deck id in a temp variable known as id
while read -r id; do
	#Skip blank decks
	[ -z "$id" ] && continue
	
	#Get cards from deck and stores into variable
	deck_cards=$(get_deck_cards "$id") || continue

	#Checks if the specified card exists within the deck
	#-q turns grep into a true or false; -i ignores capitilization; -x matches only exact text; -F treats
	#card as plaintext
	if echo "$deck_cards" | grep -qixF "$card"; then

		#Goes through each card within the deck and stores it in a temp variable (name), 
		#then either adds it to the associative array if it doesn't exist
		#or increments that card name's value by one
		while read -r name; do
			
			#Skips blank cards
			[ -z "$name" ] && continue

			#Checks if the name is within the associative array. ${counts["$name"]:-0}
			#grabs the value at the card name index, if it doesn't exist it creates a new index under
			#the card name (starting at 0) then increments by one either way.
			counts["$name"]=$(( ${counts["$name"]:-0} + 1 ))

		#Where the info for read is being gotten; essentially lists of all cards within the deck minus the
		#specified card.
		#-v grabs lines that don't match the specified card.
		done <<< "$(echo "$deck_cards" | grep -vixF "$card" || true)"
	fi
	sleep 0.5

#This specifies where read is being done (<<< "$ids"); read will read through each id in ids and store it in temp
#variable id.
done <<< "$ids"

echo "Top 20 cards for $commander:"
#Print each card with its number of times it appears across decks, highest is first
for name in "${!counts[@]}"; do
	echo "${counts[$name]} $name"

#sort -rn sorts the values in descending/highest to lowest order (-n for numerically sorted, like value counts in
#python; -r specifies that what is shown is descending order instead of ascending order)
#head -n 20 simply means to keep/show the top 20 results.
done | sort -rn | head -n 20
