module PkmnHunt
  module Validator

    # Returns true if pkmn satisfies every requirement of hunt_data.
    #   pkmn:      a Pokemon object (PE's Pokemon class)
    #   hunt_data: a HuntData instance
    def self.valid?(pkmn, hunt_data)
      return false unless pkmn.isSpecies?(hunt_data.species)
      return false unless pkmn.form == hunt_data.form

      case hunt_data.difficulty
      when :EASY
        true
      when :MEDIUM
        pkmn.nature == hunt_data.nature
      when :HARD
        pkmn.nature    == hunt_data.nature &&
          pkmn.poke_ball == hunt_data.poke_ball
      else
        false
      end
    end

    # Scans the player's party and returns [index, pokemon] for the first
    # Pokemon that satisfies the hunt, or nil if none qualifies.
    def self.find_in_party(hunt_data)
      $player.party.each_with_index do |pkmn, idx|
        return [idx, pkmn] if valid?(pkmn, hunt_data)
      end
      nil
    end

  end
end
