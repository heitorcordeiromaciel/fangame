#-------------------------------------------------------------------------------
# Global Medal Storage (save-file independent)
#-------------------------------------------------------------------------------
class PokemonGlobalMetadata
  attr_accessor :earned_medals
  attr_accessor :received_medals
   attr_accessor :medal_received_time   # NEW

  alias __medals__initialize initialize unless method_defined?(:__medals__initialize)
  def initialize
    __medals__initialize
    @earned_medals   ||= []
    @received_medals ||= []
	@medal_received_time  ||= {}
  end
end

#-------------------------------------------------------------------------------
# Medal handling and logic
#-------------------------------------------------------------------------------
module MedalSystem
  module_function

  #--------------------------------------------------------------------------
  # GAIN / EARN
  #--------------------------------------------------------------------------

  # Earns a medal silently (no popup, no UI)
  def earn(medal_id)
    medal_id = medal_id.to_sym
    return false if earned?(medal_id) || received?(medal_id)
    return false if !GameData::Medal.exists?(medal_id)
    $PokemonGlobal.earned_medals << medal_id
    return true
  end

  # Officially gives the medal to the player
  def receive(medal_id)
    medal_id = medal_id.to_sym
    return false if received?(medal_id)
    return false if !GameData::Medal.exists?(medal_id)
    $PokemonGlobal.earned_medals.delete(medal_id)
    $PokemonGlobal.received_medals << medal_id
	  $PokemonGlobal.medal_received_time[medal_id] ||= Time.now.to_i
    return true
  end
  
  def receive_all
	  count = 0
	  $PokemonGlobal.earned_medals.dup.each do |medal|
		  count += 1 if receive(medal)
	  end
	  return count
  end

  def receive_all_medals_debug
    count = 0
    GameData::Medal.each do |medal|
      next if received?(medal.id)
      count += 1 if receive(medal.id)
    end
    return count
  end

  def receive_all_NPC
    count = 0
    GameData::Medal.each do |medal|
      next if received?(medal.id)
      next if !medal.npc_givable
      count += 1 if receive(medal.id)
    end
    return count
  end

  #--------------------------------------------------------------------------
  # QUERIES
  #--------------------------------------------------------------------------

  def earned?(medal_id)
    return $PokemonGlobal.earned_medals.include?(medal_id)
  end

  def received?(medal_id)
    return $PokemonGlobal.received_medals.include?(medal_id)
  end

  def has_medal?(medal_id)
    return earned?(medal_id) || received?(medal_id)
  end

  #--------------------------------------------------------------------------
  # COUNTS
  #--------------------------------------------------------------------------

  def count
    return $PokemonGlobal.received_medals.length
  end

  def earned_count
    return $PokemonGlobal.earned_medals.length
  end

  #--------------------------------------------------------------------------
  # CONDITION CHECKING
  #--------------------------------------------------------------------------

  #--------------------------------------------------------------------------
  # Single condition evaluation
  #--------------------------------------------------------------------------
  def condition_met?(condition)
    case condition[:type]
    when :Item
      return $bag&.has?(condition[:value])
    when :Switch
      return $game_switches[condition[:value]]
    when :Medal
      return has_medal?(condition[:value])
    when :Caught
      return species_caught?(condition[:value])
    when :Seen
      return species_seen?(condition[:value])
    else
      return false
    end
  end

  #--------------------------------------------------------------------------
  # CONDITION CHECKING
  #--------------------------------------------------------------------------

  def condition_unlocked?(medal)
    # No conditions → always unlocked
    return true if !medal.has_conditions?

    results = medal.conditions.map do |cond|
      condition_met?(cond)
    end

    # Apply requirement rule
    if medal.requires_any_condition?
      #return results.any?
      results.any?
    else
      #return results.all?
      results.all?
    end
  end

  #--------------------------------------------------------------------------
  # AUTO-EARN CHECK
  #--------------------------------------------------------------------------

  def try_earn(medal_id)
    medal = GameData::Medal.try_get(medal_id)
    return false if !medal
    return false if has_medal?(medal_id)
    return false if !condition_unlocked?(medal)
    earn(medal_id)
    return true
  end
  
  #--------------------------------------------------------------------------
	# TIME HELPERS
  #--------------------------------------------------------------------------

  def time_received(medal_id)
	t = $PokemonGlobal.medal_received_time[medal_id]
	return nil if !t
	return Time.at(t)
  end

  def time_received_formatted(medal_id)
	time = time_received(medal_id)
	return nil if !time
	#return time.strftime("%Y/%m/%d")   # Change format later if you want
	return time.strftime("%d/%m/%Y")   # Change format later if you want
  end

  #--------------------------------------------------------------------------
  # HELPERS
  #--------------------------------------------------------------------------
  def species_seen?(species_id)
    dex = $player.pokedex
    return false if !dex
    return dex.seen?(species_id) || species_caught?(species_id)
  end

  def species_caught?(species_id)
    dex = $player.pokedex
    return false if !dex
    return dex.owned?(species_id)
  end
end

#-------------------------------------------------------------------------------
# Easy methods to earn medasl
def pbEarnMedal(medal_id)
  MedalSystem.earn(medal_id)
end

def pbReceiveMedal(medal_id)
  MedalSystem.receive(medal_id)
end

def pbReceiveAllMedals
  return MedalSystem.receive_all
end

def pbReceiveAllMedalsDEBUG
  return if !$DEBUG
  return MedalSystem.receive_all_medals_debug
end

#-------------------------------------------------------------------------------
# Methods to gain medals in game
#-------------------------------------------------------------------------------
# NPC method to receive all earned medals
def receive_all_NPC
  pbMessage("Well! Let's see how you've made so far...")

  #---------------------------------------------------------
  # No medals earned
  #---------------------------------------------------------
  if MedalSystem.earned_count == 0
    pbMessage("Hmm... it seems you haven't earned any new medals yet.")
    pbMessage("Keep going! I'm sure your efforts will pay off.")
    return
  else
    pbMessage("Ah, I see you've earned some medals!")
    pbMessage("Let me hand them over to you right away.")
  end

  #---------------------------------------------------------
  # Receive medals one by one
  #---------------------------------------------------------
  gained = []

  $PokemonGlobal.earned_medals.dup.each do |medal_id|
    next if !MedalSystem.receive(medal_id)
    medal = GameData::Medal.get(medal_id)

    pbMessage(_INTL(
      "You received the \\c[2]{1}\\c[0] medal!",
      medal.name
    ))

    gained << medal_id
  end

  #---------------------------------------------------------
  # Post-gain flavor
  #---------------------------------------------------------
  pbMessage(_INTL(
    "Wonderful! You earned {1} medal(s) this time.",
    gained.length
  ))

  pbMessage("Wear them with pride, and keep forging your legend!")

  #---------------------------------------------------------
  # Check completionist / total medals
  #---------------------------------------------------------
  check_total_medals_NPC
end

def check_total_medals_NPC
  total_received = MedalSystem.count
  total_medals   = GameData::Medal.count

  unlocked_any = false

  #---------------------------------------------------------
  # Medal milestones → Medal IDs
  #---------------------------------------------------------
  milestone_medals = {
    10  => :PARTICIPATIONPRIZE,
    50  => :ROOKIEMEDALIST,
    100 => :ELITEMEDALIST,
    150 => :MASTERMEDALIST,
    200 => :LEGENDMEDALIST
  }

  milestone_medals.each do |required, medal_id|
    next if total_received < required
    next if MedalSystem.has_medal?(medal_id)

    MedalSystem.receive(medal_id)
    medal = GameData::Medal.get(medal_id)

    pbMessage(_INTL(
      "Incredible! You've collected at least {1} medals!",
      required
    ))
    pbMessage(_INTL(
      "You received the \\c[2]{1}\\c[0] medal!",
      medal.name
    ))

    unlocked_any = true
  end

  #---------------------------------------------------------
  # Completionist medal (ALL medals)
  #---------------------------------------------------------
  completion_medal = :TOPMEDALIST

  if total_received >= total_medals &&
     !MedalSystem.has_medal?(completion_medal)

    MedalSystem.receive(completion_medal)
    medal = GameData::Medal.get(completion_medal)

    pbMessage("Astounding...")
    pbMessage("You've earned every medal there is to obtain!")
    pbMessage("I'm honored to give you the biggest honor I can bestow...")
    pbMessage(_INTL(
      "You received the \\c[2]{1}\\c[0] medal!",
      medal.name
    ))

    unlocked_any = true
  end

  #---------------------------------------------------------
  # Fallback flavor
  #---------------------------------------------------------
  if !unlocked_any
    pbMessage("Your collection grows steadily. Keep going!")
  end
end