# Commander Deck Card Finder Helper
Final project repo for CS 19300

Project Overview: A program where a user is able to input a commander and cards they have for a current commander deck they're building for the card game Magic: the Gathering, where it returns the top 20 cards from other commander decks who utilize the same commander and those same cards the user prompted in other decks.
--------------------------------------------------------------------------------------

Problem: The two major sites for helping to build decks for this Magic: the Gathering (MTG) format are user unfriendly. One site (known as Scryfall) is a database that houses all cards, which users can search upon based on searching specific words or functions but due to how the search feature works it can often lead to hours upon hours of searching for cards. The other site (known as EDHRec), which gives the top cards for all versions/themes of a commander for their commander deck. While helpful for filling the last 5-10 slots of a commander deck, due to its lack of specification, it's very unhelpful in building a commander deck you want from scratch, with only a few cards in the deck. The idea of this program is to be somewhere in the middle, with the specification and overall helpfulness of Scryfall but the ease of use of EDHRec (As in a user is able to give their commander and the list of cards they currently have, then the program spits back out top cards that appear in decks with the same commander and the exact same cards the user prompted within the deck).
___________________________________________________________________________________________

How it works: It utilizes Archidekt's public API to get the deck ids of decks of a specific commander. Then with those decks/deck ids, it is able to then grab the card names within those decks and then check whether or not a card name/card names are within the deck. If they are, then all the card names (that aren't the commander or a part of the user prompted card names) are added to an associative array (either a new value is added to the array or the value at that index is increased by one). After going through all the decks, it then prints out the top 20 values of the associative array.

<img width="648" height="536" alt="Screenshot 2026-11-29 173534" src="https://github.com/user-attachments/assets/55d6816d-f695-4782-a973-394acad05591" />



---------------------------------------------------------------------
Tech Stack:

  Language: Bash

  Libraries: None
  
  External Tools: curl, jq, grep, sort, head, Archidekt's API

  Data Storage: In memory

--------------------

Step by step instructions:

In order to be ran, need to have jq and curl installed. In addition, you need to have bash 4 or newer to run properly. You can clone the repo, and attempt to run by running ./recommend.sh to see if everything is installed or not. When everything is installed and bash is the correct version, cloning the repo then running ./recommend.sh will then start the program properly.

------------------------------------------------------------------
Roadmap:

-[X] Ability to grab and print deck ids for a preset commander.

-[X] Ability to grab and print deck ids for a user prompted commander.

-[X] Ability to print out all cards of a deck from a specified deck id.

-[X] Ability to keep a running total (which is then sorted in descending order) of cards that appear for decks that contain a specific, predetermined card.

-[X] Ability to keep a running total (which is then sorted in descending order) of cards that appear for decks that contain specific, predetermined list of cards.

-[X] Ability to keep a running total (which is then sorted in descending order) of cards that appear for decks that contain a list of user prompted cards.

-[X] The failsafe for when all decks obtained don't contain all cards that a user prompts (Attempts to run checks to see if decks have a diminishing amount of the user prompted cards until it reaches 0 if it still hasn't found any of the cards).

-[] A separate/alternative failsafe where if all decks obtained don't contain all cards that a user prompts, it instead finds other decks that contain cards the user prompts where the commander has the same color identity as the user prompted commander.

-[] Auto correct for missing punctuation

-[] Making user input for cards easier to perform (I.E. some cards have two sides, requiring differing forms of splitting the card up. A quality of life update where typing one side would automatically assume the full card)

---------------------------------------------------
Demo:
https://youtu.be/RQSUpLiIYQE
__________________________________________________________

ONE FINAL NOTE:
When running the program, due to Archidekt's API/servers, they hate having multiple requests in a short span of time/high amounts of traffic, as well as limiting the amount of pages one can access. Because of this, I have had to A. add intentional pauses in order to stay within the limits of the API (which means adding more and more cards in a prompt takes longer and longer to complete) and B. limit the max decks allowed to a very small number (It is the max variable towards the top in recommend.sh. For the demo and the script itself I have left the max at 20, making testing easy but not as accurate as it could be. You can change the max variable, just be wary of longer processing time, more decks that the program has to go through).
-
