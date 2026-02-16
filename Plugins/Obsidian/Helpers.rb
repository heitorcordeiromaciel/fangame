def conditional_choice(message, choices_hash, no_choice_message)
  available_choices = []

  choices_hash.each do |switch_id, choice_text|
    available_choices << choice_text if $game_switches[switch_id]
  end

  if available_choices.empty?
    pbMessage(no_choice_message)
    return nil
  end

  choice = pbMessage(message, available_choices, -1)
  return available_choices[choice]
end


# Usage:
# result = conditional_choice(
#   "What do you want to do?",
#   {
#     10 => "Test1",
#     2  => "Test2"
#   },
#   "Nothing interesting happens..."
# )

# case result
# when "Test1"
#   pbMessage("You chose Test1!")
# when "Test2"
#   pbMessage("You chose Test2!")
# end

def getAbilityIndex(species, ability_name)
  return nil unless ability_name && species

  ability_sym = case ability_name
                when Symbol
                  ability_name
                when String
                  ability_name.to_sym
                when GameData::Ability
                  ability_name.id
                else
                  return nil
                end

  sp_data = GameData::Species.get(species)
  sp_data.abilities.each_with_index do |a, i|
    return i if a == ability_sym
  end

  sp_data.hidden_abilities.each_with_index do |a, i|
    return i + 2 if a == ability_sym
  end

  nil
end