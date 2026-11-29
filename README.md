# Commander Deck Card Finder Helper
Final project repo for CS 19300

Project Overview: A program where a user is able to input a commander and cards they have for a current commander deck they're building for the card game Magic: the Gathering, where it returns the top 20 cards from other commander decks who utilize the same commander and those same cards the user prompted in other decks.

Problem: The two major sites for helping to build decks for this Magic: the Gathering (MTG) format are user unfriendly. One site (known as Scryfall) is a database that houses all cards, which users can search upon based on searching specific words or functions but due to how the search feature works it can often lead to hours upon hours of searching for cards. The other site (known as EDHRec), which gives the top cards for all versions/themes of a commander for their commander deck. While helpful for filling the last 5-10 slots of a commander deck, due to its lack of specification, it's very unhelpful in building a commander deck you want from scratch, with only a few cards in the deck. The idea of this program is to be somewhere in the middle, with the specification and overall helpfulness of Scryfall but the ease of use of EDHRec.

How it works: It utilizes Archidekt's public API to get the deck ids of decks of a specific commander. Then with those decks/deck ids, it is able to then grab the card names within those decks and then check whether or not a card name/card names are within the deck. If they are, then all the card names (that aren't the commander or a part of the user prompted card names) are added to an associative array (either a new value is added to the array or the value at that index is increased by one). After going through all the decks, it then prints out the top 20 values of the associative array.


Eisenhower Matrix:

DO: Get user input, download decklists for testing, then from those decklists and user input, return cards that appear in decks with the exact same cards and commander.

SCHEDULE: If no deck contains all cards the user inputted, go through all decks that contain atleast X amount of cards. Similarly, maybe decks with the same color identity as inputted 
commander and contains cards user inputted (or some of them for when necessary), it also becomes included in the count.

DELEGATE: curl and jq for JSON related things, uniq for counting amount of times cards appear for decks that are allowed and sort (maybe) for sorting through top results and then lesser results to the bottom.

DELETE: A full on website/webpage, Postgres.
