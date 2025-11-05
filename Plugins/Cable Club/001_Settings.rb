module CableClub
  DEFAULT_HOST = "127.0.0.1"
  DEFAULT_PORT = 25565

  config_path = File.join(Dir.pwd, "multiplayer.ini")
  host = DEFAULT_HOST
  port = DEFAULT_PORT

  if File.exist?(config_path)
    File.readlines(config_path).each do |line|
      line.strip!
      next if line.empty? || line.start_with?("#")
      key, value = line.split("=", 2)
      case key.downcase
      when "host"
        host = value
      when "port"
        port = value.to_i
      end
    end
  end

  HOST = host
  PORT = port
  
  FOLDER_FOR_BATTLE_PRESETS = "OnlinePresets"
  
  ONLINE_TRAINER_TYPE_LIST = [
    [:POKEMONTRAINER_Red,:POKEMONTRAINER_Leaf],
    [:PSYCHIC_M,:PSYCHIC_F],
    [:BLACKBELT,:CRUSHGIRL],
    [:COOLTRAINER_M,:COOLTRAINER_F]
  ]
  
  ONLINE_WIN_SPEECHES_LIST = [
    _INTL("I won!"),
    _INTL("It's all thanks to my team."),
    _INTL("We secured the victory!"),
    _INTL("This battle was fun, wasn't it?")
  ]
  ONLINE_LOSE_SPEECHES_LIST = [
    _INTL("I lost..."),
    _INTL("I was confident in my team too."),
    _INTL("That was the one thing I wanted to avoid."),
    _INTL("This battle was fun, wasn't it?")
  ]
  
  ENABLE_RECORD_MIXER = false
  
  # If true, Sketch fails when used.
  # If false, Sketch is undone after battle
  DISABLE_SKETCH_ONLINE = true
end