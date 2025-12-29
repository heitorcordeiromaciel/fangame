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
