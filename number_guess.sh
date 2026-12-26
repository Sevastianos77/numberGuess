#!/bin/bash
#4

PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

SECRET_NUMBER=$(( RANDOM % 1000 + 1 ))

echo "Enter your username:"
read USERNAME

USER_ROW=$($PSQL "SELECT user_id, games_played, COALESCE(best_game::text, '') FROM users WHERE username='$USERNAME';")

if [[ -z $USER_ROW ]]
then
  INSERT_USER=$($PSQL "INSERT INTO users(username) VALUES('$USERNAME');")
  USER_ID=$($PSQL "SELECT user_id FROM users WHERE username='$USERNAME';")
  GAMES_PLAYED=0
  BEST_GAME=""
  echo "Welcome, $USERNAME! It looks like this is your first time here."
else
  IFS="|" read -r USER_ID GAMES_PLAYED BEST_GAME <<< "$USER_ROW"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

echo "Guess the secret number between 1 and 1000:"
TRIES=0

while true
do
  read GUESS

  if [[ ! $GUESS =~ ^-?[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  TRIES=$(( TRIES + 1 ))

  if (( GUESS > SECRET_NUMBER ))
  then
    echo "It's lower than that, guess again:"
  elif (( GUESS < SECRET_NUMBER ))
  then
    echo "It's higher than that, guess again:"
  else
    break
  fi
done

$PSQL "INSERT INTO games(user_id, guesses, secret_number) VALUES($USER_ID, $TRIES, $SECRET_NUMBER);" > /dev/null

NEW_GAMES_PLAYED=$(( GAMES_PLAYED + 1 ))
if [[ -z $BEST_GAME ]] || (( TRIES < BEST_GAME ))
then
  NEW_BEST_GAME=$TRIES
else
  NEW_BEST_GAME=$BEST_GAME
fi

$PSQL "UPDATE users SET games_played=$NEW_GAMES_PLAYED, best_game=$NEW_BEST_GAME WHERE user_id=$USER_ID;" > /dev/null

echo "You guessed it in $TRIES tries. The secret number was $SECRET_NUMBER. Nice job!"
