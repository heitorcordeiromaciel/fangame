module PasteBattle
  TRAINER_TYPE = :PASTEBATTLE_NPC

  #=============================================================================
  # COMPILE STEP — called during game compilation
  # Reads pokepaste .txt files, parses them, and saves the parsed hashes into
  # .rxdata files. After compiling, the .txt files are no longer needed.
  #=============================================================================
  def self.compile_teams
    compile_team_pool(SINGLES_LIST, SINGLES_DATA, "singles")
    compile_team_pool(DOUBLES_LIST, DOUBLES_DATA, "doubles")
  end

  def self.compile_team_pool(list_file, out_file, label)
    unless File.exist?(list_file)
      Console.echo_warn("PasteBattle: Pool file not found: #{list_file} — skipping #{label} compile")
      return
    end
    filenames = File.readlines(list_file).map(&:strip).reject { |l| l.empty? || l.start_with?("#") }
    if filenames.empty?
      Console.echo_warn("PasteBattle: No teams listed in #{list_file}")
      return
    end
    all_teams = []
    filenames.each do |fname|
      path = File.join(TEAMS_DIR, fname)
      unless File.exist?(path)
        Console.echo_warn("PasteBattle: Team file not found: #{path}, skipping")
        next
      end
      text = File.read(path)
      parsed = parse(text)
      if parsed.empty?
        Console.echo_warn("PasteBattle: No valid Pokemon in #{path}, skipping")
        next
      end
      all_teams << parsed
    end
    if all_teams.empty?
      Console.echo_warn("PasteBattle: No valid teams compiled for #{label}")
      return
    end
    save_data(all_teams, out_file)
    Console.echo("PasteBattle: Compiled #{all_teams.length} #{label} team(s) → #{out_file}")
  end

  #=============================================================================
  # RUNTIME — load compiled data and start battles
  #=============================================================================

  #-----------------------------------------------------------------------------
  # Load compiled teams from .rxdata, pick one at random, build Pokemon objects
  #-----------------------------------------------------------------------------
  def self.load_random_opponent(data_file)
    unless File.exist?(data_file)
      Console.echo_warn("PasteBattle: Compiled data not found: #{data_file} — did you compile?")
      return nil
    end
    all_teams = load_data(data_file)
    if all_teams.nil? || all_teams.empty?
      Console.echo_warn("PasteBattle: No teams in #{data_file}")
      return nil
    end
    team_data = all_teams.sample
    party = team_data.map { |data| build_pokemon(data) }.compact
    party.empty? ? nil : party
  end

  #-----------------------------------------------------------------------------
  # Build an NPCTrainer with a party loaded from compiled team data
  #-----------------------------------------------------------------------------
  def self.build_opponent_trainer(party)
    trainer = NPCTrainer.new(TRAINER_NAME, TRAINER_TYPE)
    trainer.id = $player.make_foreign_ID
    trainer.items = [:MEGARING, :ZRING, :TERAORB]
    trainer.party = party
    trainer
  end

  #-----------------------------------------------------------------------------
  # Start a singles battle against a random compiled team
  # Call from an event script: PasteBattle.start_singles_battle
  #-----------------------------------------------------------------------------
  def self.start_singles_battle
    party = load_random_opponent(SINGLES_DATA)
    unless party
      pbMessage(_INTL("No opponent team could be loaded."))
      return false
    end
    trainer = build_opponent_trainer(party)
    setBattleRule("canLose")
    setBattleRule("setStyle")
    setBattleRule("noMoney")
    setBattleRule("noExp")
    setBattleRule("single")
    TrainerBattle.start(trainer)
  end

  #-----------------------------------------------------------------------------
  # Start a doubles battle against a random compiled team
  # Call from an event script: PasteBattle.start_doubles_battle
  #-----------------------------------------------------------------------------
  def self.start_doubles_battle
    party = load_random_opponent(DOUBLES_DATA)
    unless party
      pbMessage(_INTL("No opponent team could be loaded."))
      return false
    end
    trainer = build_opponent_trainer(party)
    setBattleRule("canLose")
    setBattleRule("setStyle")
    setBattleRule("noMoney")
    setBattleRule("noExp")
    setBattleRule("double")
    TrainerBattle.start(trainer)
  end
end

#===============================================================================
# Hook into the Essentials compile process
# This runs automatically when the game is compiled from the editor
#===============================================================================
module Compiler
  class << self
    alias_method :compile_all_without_paste_battle, :compile_all

    def compile_all(*args)
      compile_all_without_paste_battle(*args)
      PasteBattle.compile_teams
    end
  end
end
