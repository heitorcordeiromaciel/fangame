module PasteBattle
  # Default level for imported Pokemon (pokepaste omits level for level 100)
  DEFAULT_LEVEL = 100

  # --- Battle system config ---

  # Folder containing opponent team pokepaste .txt files
  TEAMS_DIR = "PBS/teams"

  # Pool list files (one team filename per line, # for comments)
  SINGLES_LIST = "PBS/singleteams.txt"
  DOUBLES_LIST = "PBS/doubleteams.txt"

  # Compiled team data output (generated during compile, loaded at runtime)
  SINGLES_DATA = "Data/singles_teams.rxdata"
  DOUBLES_DATA = "Data/doubles_teams.rxdata"

  # Default opponent trainer name and sprite
  TRAINER_NAME = "Red"
  TRAINER_SPRITE = "POKEMONTRAINER_Red"
end


# PasteBattle.start_singles_battle

# PasteBattle.start_doubles_battle
