module QuestModule
  
  # You don't actually need to add any information, but the respective fields in the UI will be blank or "???"
  # I included this here mostly as an example of what not to do, but also to show it's a thing that exists
  Quest0 = {
  
  }
  
  # Here's the simplest example of a single-stage quest with everything specified
  Quest1 = {
    :ID => "1",
    :Name => "Introductions",
    :QuestGiver => "Mom",
    :Stage1 => "Grab the mail from the mailbox.",
    :Stage2 => "Deliver mail to mom.",
    :Location1 => "Solvheim Town",
    :Location2 => "Your house.",
    :QuestDescription => "Mom asked you to get the mail for her, she's waiting for something important.",
    :RewardString => "nil"
  }
  
  # Here's an extension of the above that includes multiple stages
  Quest2 = {
    :ID => "2",
    :Name => "Your big day!",
    :QuestGiver => "Mom",
    :Stage1 => "Get to Professor Drakon's lab.",
    :Stage2 => "Follow Ingrid to Sigrid's home.",
    :Stage3 => "Get your first Pokémon",
    :Location1 => "Solvheim Town",
    :Location2 => "Solvheim Town",
    :Location3 => "Solvheim Town",
    :QuestDescription => "It's your big day! finally time to get your first Pokémon and start a journey.",
    :RewardString => "nil"
  }
  
  # Here's an example of a quest with lots of stages that also doesn't have a stage location defined for every stage
  Quest3 = {
    :ID => "3",
    :Name => "The Vallaran League",
    :QuestGiver => "Professor Drakon",
    :Stage1 => "Beat the Virellia Town gym!",
    :Stage2 => "B",
    :Stage3 => "C",
    :Stage4 => "D",
    :Stage5 => "E",
    :Stage6 => "F",
    :Stage7 => "G",
    :Stage8 => "H",
    :Stage9 => "I",
    :Location1 => "Virellia Town",
    :Location2 => "nil",
    :Location3 => "nil",
    :Location4 => "nil",
    :Location5 => "nil",
    :Location6 => "nil",
    :Location7 => "nil",
    :Location8 => "nil",
    :Location9 => "nil",
    :QuestDescription => "The Vallaran League has reopened and Professor Drakon thinks you have the potential to be the very best!",
    :RewardString => "nil"
  }
  
  # Here's an example of not defining the quest giver and reward text
  Quest4 = {
    :ID => "4",
    :Name => "The Vallaran Pokédex",
    :QuestGiver => "Professor Drakon",
    :Stage1 => "Complete the Vallaran Pokédex",
    :Location1 => "Vallara",
    :QuestDescription => "Catch all Pokémon native to the Vallara region",
    :RewardString => "???"
  }
  
  # Other random examples you can look at if you want to fill out the UI and check out the page scrolling
  Quest5 = {
    :ID => "5",
    :Name => "The Phantump Menace",
    :QuestGiver => "Isilde",
    :Stage1 => "Find the woman's purse",
    :Stage2 => "Return to the woman",
    :Location1 => "Solvheim Woods",
    :Location2 => "Solvheim Woods",
    :QuestDescription => "A Phantum in Solvheim Woods stole a woman's purse, find it and return it to her.",
    :RewardString => "???"
  }
  
  Quest6 = {
    :ID => "6",
    :Name => "The journey begins",
    :QuestGiver => "Professor Oak",
    :Stage1 => "Deliver the parcel to the Pokémon Mart in Viridian City.",
    :Stage2 => "Return to the Professor.",
    :Location1 => "Viridian City",
    :Location2 => "nil",
    :QuestDescription => "The Professor has entrusted me with an important delivery for the Viridian City Pokémon Mart. This is my first task, best not mess it up!",
    :RewardString => "nil"
  }
  
  Quest7 = {
    :ID => "7",
    :Name => "Close encounters of the... first kind?",
    :QuestGiver => "nil",
    :Stage1 => "Make contact with the strange creatures.",
    :Location1 => "Rock Tunnel",
    :QuestDescription => "A sudden burst of light, and then...! What are you?",
    :RewardString => "A possible probing."
  }
  
  Quest8 = {
    :ID => "8",
    :Name => "These boots were made for walking",
    :QuestGiver => "Musician #1",
    :Stage1 => "Listen to the musician's, uhh, music.",
    :Stage2 => "Find the source of the power outage.",
    :Location1 => "nil",
    :Location2 => "Celadon City Sewers",
    :QuestDescription => "A musician was feeling down because he thinks no one likes his music. I should help him drum up some business."
  }
  
  Quest9 = {
    :ID => "9",
    :Name => "Got any grapes?",
    :QuestGiver => "Duck",
    :Stage1 => "Listen to The Duck Song.",
    :Stage2 => "Try not to sing it all day.",
    :Location1 => "YouTube",
    :QuestDescription => "Let's try to revive old memes by listening to this funny song about a duck wanting grapes.",
    :RewardString => "A loss of braincells. Hurray!"
  }
  
  Quest10 = {
    :ID => "10",
    :Name => "Singing in the rain",
    :QuestGiver => "Some old dude",
    :Stage1 => "I've run out of things to write.",
    :Stage2 => "If you're reading this, I hope you have a great day!",
    :Location1 => "Somewhere prone to rain?",
    :QuestDescription => "Whatever you want it to be.",
    :RewardString => "Wet clothes."
  }
  
  Quest11 = {
    :ID => "11",
    :Name => "When is this list going to end?",
    :QuestGiver => "Me",
    :Stage1 => "When IS this list going to end?",
    :Stage2 => "123",
    :Stage3 => "456",
    :Stage4 => "789",
    :QuestDescription => "I'm losing my sanity.",
    :RewardString => "nil"
  }
  
  Quest12 = {
    :ID => "12",
    :Name => "The laaast melon",
    :QuestGiver => "Some stupid dodo",
    :Stage1 => "Fight for the last of the food.",
    :Stage2 => "Don't die.",
    :Location1 => "A volcano/cliff thing?",
    :Location2 => "Good advice for life.",
    :QuestDescription => "Tea and biscuits, anyone?",
    :RewardString => "Food, glorious food!"
  }

end
