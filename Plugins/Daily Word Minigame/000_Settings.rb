module DailyWordGame
    #====================================================================================
    #================================ General Settings ==================================
    #====================================================================================

    #------------------------------------------------------------------------------------
    #  If true, the player can only guess words that are included in the Dictionary 
    #  files. If false, they can enter any combination of letters.
    #------------------------------------------------------------------------------------
    FORCE_DICTIONARY_WORD = true

    #------------------------------------------------------------------------------------
    #  Only words with LETTER_COUNT letters will be compiled into the game from the
    #  Dictionary and Solutions folders. This can be an integer or an array of two
    #  integers as an inclusive range, [lower limit, upper limit].
    #  Examples:    5    [3, 6]
    #  NOTE: The player will be required to always guess words of the same letter
    #  count. If you change this from the default of 5 letters, unless you've filled 
    #  out the Dictionary files with any real word that have letter counts that
    #  match your new count/range, it's recommended that you set FORCE_DICTIONARY_WORD
    #  to false.
    #------------------------------------------------------------------------------------
    LETTER_COUNT = 5

    #------------------------------------------------------------------------------------
    # Set the number of chances the player gets to guess the word in each minigame.
    #------------------------------------------------------------------------------------
    DEFAULT_GUESS_CHANCES = 6

    #------------------------------------------------------------------------------------
    #  Define the keyboards the player has access to. If Text Entry in Options is set to 
    #  Cursor, these keyboards will appear on screen and the player can swap between them
    #  using JUMPUP and JUMPDOWN. If Text Entry is set to Keyboard, only characters
    #  included in ANY of the defined keyboards can be typed. If no keyboards are defined
    #  here, a QWERTY and ABC keyboard will be available.
    #  Use the format [String of Letters, Keyboard Name, $game_switch ID]
    #  - String of Letters => Include a string of all letters to appear in the keyboard,
    #                         starting from the top left. Each row is 13 characters long.
    #                         Use a space to show a gap in the keyboard.
    #  - Keyboard Name => UNUSED. Set the name of the keyboard.
    #  - $game_switch ID => Optional. Set the ID of a $game_switch that needs to be true
    #                         for this keyboard to appear as an option.
    #------------------------------------------------------------------------------------
    KEYBOARDS = [
      ["QWERTYUIOP   " + "ASDFGHJKL    " + "ZXCVBNM      ", _INTL("QWERTY")],
      ["ABCDEFGHIJKLM" + "NOPQRSTUVWXYZ", _INTL("ABC")],
      # ["ZYXWVUTSRQPON" + "MLKJIHGFEDCBA", _INTL("Backwards")],
      # ["QQQQQQQQQQQQQ" + "QQQQ     QQQQ", _INTL("All Q"), 100],
    ]

    #------------------------------------------------------------------------------------
    #  The name of the theme used for the minigame UI. Set it to a name of a folder in 
    #  UI/Daily Word Minigame/Themes
    #------------------------------------------------------------------------------------
    THEME = "Dark"


    #====================================================================================
    #============================== Daily Game Settings =================================
    #====================================================================================
    
    #------------------------------------------------------------------------------------
    #  If true, the player can play the daily game multiple times to try and guess the 
    #  daily word even if they lose. If false, they only get to play the daily game once
    #  per day.
    #------------------------------------------------------------------------------------
    DAILY_ALLOW_RETRY = true
    
    #------------------------------------------------------------------------------------
    #  If the player tries to play the daily game again, but they've already guessed the
    #  word correctly, this string will be shown.
    #------------------------------------------------------------------------------------
    DAILY_DEFAULT_WON_TEXT = _INTL("You've already won today's game!")
    
    #------------------------------------------------------------------------------------
    #  If the player tries to play the daily game again, but they've already lost once
    #  and DAILY_ALLOW_RETRY is false, this string will be shown.
    #------------------------------------------------------------------------------------
    DAILY_DEFAULT_LOST_TEXT = _INTL("You've lost today's game.")
    
    #------------------------------------------------------------------------------------
    #  If the player tries to play the daily game again, but they've already lost once
    #  and DAILY_ALLOW_RETRY is true, this string will be shown.
    #------------------------------------------------------------------------------------
    DAILY_DEFAULT_RETRY_TEXT = _INTL("You've already tried today's game. Try again?")


    #====================================================================================
    #============================== Random Word Settings ================================
    #====================================================================================

    #------------------------------------------------------------------------------------
    #  If true, words the player has already seen can be used when a random word is
    #  picked as a solution.
    #------------------------------------------------------------------------------------
    RANDOM_ALLOW_REPEATS = false

end