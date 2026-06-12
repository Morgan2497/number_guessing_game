#!/bin/bash
# Commit 2: Initializing random engine
# Commit 3: Database checking setup
# Commit 4: Main looping engine
# Commit 5: Database update algorithms
# Commit 6: Production deployment ready
#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Randomly generate a secret number between 1 and 1000
SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

# Prompt user for their name
echo "Enter your username:"
read USERNAME

# Check username in db
USER_DATA=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME';")

# If user is not found
if [[ -z $USER_DATA ]] 
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Insert new user with 0 games played and NULL best_game
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username, games_played) VALUES('$USERNAME', 0);")
  GAMES_PLAYED=0
  BEST_GAME=""
else
  # Parse out existing user stats safely
  GAMES_PLAYED=$(echo "$USER_DATA" | cut -d'|' -f1)
  BEST_GAME=$(echo "$USER_DATA" | cut -d'|' -f2)
  
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Print the opening guess prompt
echo "Guess the secret number between 1 and 1000:"
GUESS_COUNT=0

# Start an infinite loop that runs until they guess the correct number
while true
do
  read GUESS
  
  # Check if the input is a valid integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
  else
    (( GUESS_COUNT++ ))
    
    if [[ $GUESS -eq $SECRET_NUMBER ]]
    then
      break
    elif [[ $GUESS -gt $SECRET_NUMBER ]]
    then
      echo "It's lower than that, guess again:"
    else
      echo "It's higher than that, guess again:"
    fi
  fi
done

# Print the required winning message exactly as requested
echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET_NUMBER. Nice job!"

# Calculate new games played value safely
NEW_GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))

# Evaluate if this game is their new personal high score safely
if [[ -z $BEST_GAME || $GUESS_COUNT -lt $BEST_GAME ]]
then
  NEW_BEST_GAME=$GUESS_COUNT
else
  NEW_BEST_GAME=$BEST_GAME
fi

# Run one final clean UPDATE statement directly
UPDATE_STATS_RESULT=$($PSQL "UPDATE users SET games_played = $NEW_GAMES_PLAYED, best_game = $NEW_BEST_GAME WHERE username = '$USERNAME';")