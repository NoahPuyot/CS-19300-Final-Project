#!/usr/bin/env bash
#What will go through decks, then find cards that are in all decks that contain cards and the commander a user inputs.
#IMPORTANT THINGS/EXPLANATIONS OF COMPLEX PARTS OF CODES IN CAPS LOCK
#Syntax things for personal rememberance & learning purposes in normal sentence structure

#Runs common.sh and import.sh in this script (RIGHT NOW USEFUL FOR GAINING ACCESS TO import.sh FUNCTIONS)
source "$(dirname "${BASH_SOURCE[0]}")/lib/common.sh"
source "$(dirname "${BASH_SOURCE[0]}")/import.sh"

#Can set other max values for fun!
max=20

#Prompts user to ask for a commander (They have to type).
read -r -p "Commander: " commander

#If nothing was entered, simply end program and give reason why.
[ -n "$commander" ] || { echo "No commander given."; exit 1; }

#Variable for user inputted cards
cards=""

echo "Enter cards one at a time, press Enter on an empty line when completed"
while true; do
	
	#Get user input for a card
	read -r -p "Card: " card
	
	#Ends loop on empty line
	[ -z "$card" ] && break
	
	#If first card, simply adds card to cards variable; Otherwise adds card to cards variable with | before it
	if [ -z "$cards" ]; then
		cards="$card"
	else
		cards="$cards|$card"
	fi
done

#If nothing was entered, simply end program and give reason why
[ -n "$cards" ] || { echo "No cards entered."; exit 1; }

#IFS is built-in variable that allows read -a to split using | instead of spaces (since card names usually have spaces).
IFS='|' read -r -a card_list <<< "$cards"

#For the scheduled feature, gets the length of the card_list minus one.
min=$((${#card_list[@]} - 1))

#If nothing was entered, simply end program and give reason why
[ -n "$commander" ] || { echo "No commander given."; exit 1; }

#Get ids of decks (up to max) for specified commander and store in a variable
ids=$(get_decks_ids "$commander" "$max")

#Same trick as before, prints id's to be counted by grep -c . to see how many ids there actually are.
#|| true runs if no deck is found (If grep -c . found zero lines it would instead see it as a success instead of an
#error, resulting in count being 0).
count=$(echo -n "$ids" | grep -c . || true)

#Creates an Associative Array (An array indexed by text rather than index numbers)
#counts - Associative array for holding cards within decks
#decks - Associative array for holding deck ids for the loop and for the scheduled feature.
declare -A counts
declare -A decks

#Check for if all decks don't contain all cards listed (Will then slowly go through, seeing if decks contain atleast X
#amount of cards.
#Matched for when failsafe check is happening.
found=false
matched=false


#THE WHOLE POINT OF THIS LOOP IS TO GO THROUGH ID'S IN VARIABLE IDS, THEN FROM THERE CHECK IF ALL CARDS FROM CARD_LIST EXIST INSIDE THE DECK. IF IT DOES THEN ADD ALL OTHER CARDS FROM THE DECK TO THE ASSOCIATIVE ARRAY COUNTS. OTHERWISE, CONTINUE TO THE NEXT DECK.

#Goes through variable ids and stores each new deck id in a temp variable known as id
while read -r id; do
	#Skip blank decks
	[ -z "$id" ] && continue
	
	#Get cards from deck and stores into variable
	deck_cards=$(get_deck_cards "$id") || continue
	decks["$id"]="$deck_cards"

	#Temp variable that will check if a deck is "valid" or not
	hasAllCards=true
	
	#card_list[@] is a shorthand for going through each value within card_list
	for card in "${card_list[@]}"; do

		#Checks if deck does not specifically have one of the cards within the card list
		#If it doesn't, automatically stops check and goes to the next deck.
		#-q turns grep into a true or false; -i ignores capitilization; -x matches only exact text; -F treats
		#card as plaintext
		if ! echo "${decks[$id]}"| grep -qixF "$card"; then
			hasAllCards=false
			break
		fi
	done
	
	#If deck has all the cards, then continue the code!
	if [ "$hasAllCards" = true ]; then

		matched=true
		found=true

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

		#-v grabs lines that don't match the specified card; <(printf '%s\n' ...) will print out the
		#cards and commander in the format in a file for grep -f to use (-f essentially will run grep on all
		#the contents of a file, and since we are printing out the contents of card_list and commander in the
		#structure of a file, it will run grep -f properly).

		#printf '%s\n' pretty much the same as in java, prints out a formatted string based on what is specified
		#In this case, it will print out each value in card_list, then finally the commander, and after each
		#will print on a new line (%s specifies that's where a string will be printed; \n specifies new line).
		done <<< "$(echo "$deck_cards" | grep -vixFf <(printf '%s\n' "${card_list[@]}" "$commander") || true)"
	fi
	sleep 0.5

#This specifies where read is being done (<<< "$ids"); read will read through each id in ids and store it in temp
#variable id.
done <<< "$ids"


#THE POINT OF THIS LOOP IS IF NO CARDS HAVE BEEN ADDED TO THE COUNTS ASSOCIATIVE ARRAY, THEN WE GO BACK AND LOOK FOR X CARDS THROUGHOUT ALL FOUND DECKS, WHERE X IS THE NUMBER OF CARDS IN CARD_LIST - 1. IF WE STILL HAVEN'T FOUND CARDS, REPEAT THIS PROJECT WITH X - 1, THEN X - 2, THEN SO ON SO FORTH UNTIL EITHER CARDS HAVE BEEN ADDED TO COUNTS OR X HAS REACHED0. 
if [ "$found" = false ]; then

	#-gt is greater than
	while [ "$min" -gt 0 ]; do
		
		#!all_decks[@] goes through all indexes instead of all values at all indexes
		for id in "${!decks[@]}"; do

			#Counter to see if X amount of cards from card_list appear in a deck
			foundCards=0

			for card in "${card_list[@]}"; do
				if echo "${decks[$id]}" | grep -qixF "$card"; then
					foundCards=$((foundCards + 1))
				fi
			done
			
			#If X amount of cards have been found from card_list, add to count!
			if [ "$foundCards" -ge "$min" ]; then
				matched=true
				while read -r name; do
					[ -z "$name" ] && continue
					counts["$name"]=$(( ${counts["$name"]:-0} + 1 ))
				done <<< "$(echo "${decks[$id]}" | grep -vixFf <(printf '%s\n' "${card_list[@]}" "$commander") || true)"
			fi
		done
		
		[ "$matched" = true ] && break
		min=$((min - 1))
	done
fi

echo "Top 20 cards for $commander and cards:"
for card in "${card_list[@]}"; do
	echo "$card"
done
echo

if [ "$matched" = false ] && [ "$found" = false ]; then
	echo "No such cards"
	exit
fi	

#Print each card with its number of times it appears across decks, highest is first
for name in "${!counts[@]}"; do
	echo "${counts[$name]} $name"

#sort -rn sorts the values in descending/highest to lowest order (-n for numerically sorted, like value counts in
#python; -r specifies that what is shown is descending order instead of ascending order)
#head -n 20 simply means to keep/show the top 20 results.
done | sort -rn | head -n 20
