module Compiler
  module_function

  def compile_daily_word_game_dictionary
    Console.echo_li(_INTL("Compiling Daily Word Game dictionary files..."))
    letter_range = (DailyWordGame::LETTER_COUNT.is_a?(Array) ? DailyWordGame::LETTER_COUNT.sort : [DailyWordGame::LETTER_COUNT, DailyWordGame::LETTER_COUNT] )
    dic_lists = {}
    Dir.chdir("Plugins/Daily Word Minigame/Dictionary") do
      Dir.glob("*.txt") do |b|
        base_name = File.basename(b, ".txt")
        group = nil
        if base_name == "dictionary" 
          group = "base"
        elsif b.start_with?("dictionary_")
          group = File.basename(b.delete_prefix("dictionary_").downcase, '.*')
        else
          next
        end
        File.open(b, "rb") do |f|
          f.each_line do |line|
            line.force_encoding(Encoding::UTF_8)
            next if line[/^\#/]
            line = prepline(line)
            next unless Regexp.new(%r{\A\p{L}{#{letter_range[0]},#{letter_range[1]}}\z}).match?(line)
            dic_lists[group] ||= []
            dic_lists[group].push(line.upcase)
          end
        end
      end
    end
    dic_lists.each { |key, value| dic_lists[key] = value.uniq.sort }
    save_data(dic_lists, "Data/daily_word_game_dictionary.dat")
    Console.echo_done(true)
  end

  def compile_daily_word_game_solutions
    Console.echo_li(_INTL("Compiling Daily Word Game solution files..."))
    letter_range = (DailyWordGame::LETTER_COUNT.is_a?(Array) ? DailyWordGame::LETTER_COUNT.sort : [DailyWordGame::LETTER_COUNT, DailyWordGame::LETTER_COUNT] )
    random_lists = {}
    daily_lists = {}
    Dir.chdir("Plugins/Daily Word Minigame/Solutions") do
      Dir.glob("*.txt") do |b|
        base_name = File.basename(b, ".txt")
        list = nil
        group = nil
        if base_name == "random"
          list = 0
          group = "base"
        elsif b.start_with?("random_")
          list = 0
          group = File.basename(b.delete_prefix("random_").downcase, '.*')
        elsif base_name == "daily"
          list = 1
          group = "base"
        elsif b.start_with?("daily_")
          list = 1
          group = File.basename(b.delete_prefix("daily_").downcase, '.*')
        else
          next
        end
        File.open(b, "rb") do |f|
          f.each_line do |line|
            line.force_encoding(Encoding::UTF_8)
            next if line[/^\#/]
            line = prepline(line)
            next unless Regexp.new(%r{\A\p{L}{#{letter_range[0]},#{letter_range[1]}}\z}).match?(line)
            if list == 0
              random_lists[group] ||= []
              random_lists[group].push(line.upcase)
            elsif list == 1
              daily_lists[group] ||= []
              daily_lists[group].push(line.upcase)
            end
          end
        end
      end
    end
    random_lists.each { |key, value| random_lists[key] = value.uniq.sort }
    save_data(random_lists, "Data/daily_word_game_random.dat")
    # daily_lists.each { |key, value| daily_lists[key] = value.uniq.sort } # Dont sort or remove multiples for dailies
    save_data(daily_lists, "Data/daily_word_game_daily.dat")
    Console.echo_done(true)
  end

  Compiler.singleton_class.send(:alias_method, :daily_word_game_compile_pbs, :compile_pbs_files)
  def compile_pbs_files
    daily_word_game_compile_pbs
    compile_daily_word_game_dictionary
    compile_daily_word_game_solutions
  end

end

class Game_Temp
  attr_accessor :daily_word_game_dictionary
  attr_accessor :daily_word_game_random
  attr_accessor :daily_word_game_daily
end
module DailyWordGame
  module_function

  def get_daily_word
    list = get_daily || []
    now = pbGetTimeNow
    today = now.strftime("%Y-%m-%d")
    if !$PokemonGlobal.dwg_daily_tracker[today]
      start = $PokemonGlobal.dwg_daily_tracker[:start]
      diff = ((now - start) / 86400).to_i
      word = list[diff]
      if word.nil?
        Console.echo_warn _INTL("Daily pool has been fully used. Using random word.") unless list.empty?
        word = get_random_word
      end
      $PokemonGlobal.dwg_daily_tracker[today] = [word, nil]
			if diff > 0 && $PokemonGlobal.dwg_daily_tracker[:streak] > 0
				yesterday = (pbGetTimeNow - 86400).strftime("%Y-%m-%d")
				if !$PokemonGlobal.dwg_daily_tracker[yesterday] || !$PokemonGlobal.dwg_daily_tracker[yesterday][1]
					$PokemonGlobal.dwg_daily_tracker[:streak] = 0
				end
			end
    end
    return $PokemonGlobal.dwg_daily_tracker[today]
  end

  def get_random_word
    pool = get_random
    if !RANDOM_ALLOW_REPEATS && $PokemonGlobal.dwg_used_words
      pool = pool - $PokemonGlobal.dwg_used_words
    end
    word = pool.sample
    if word.nil?
      Console.echo_warn _INTL("Random word pool empty. Using full list.")
      word = get_random.sample
    end
    return word
  end

  def log_used_word(word)
    $PokemonGlobal.dwg_used_words ||= []
    $PokemonGlobal.dwg_used_words.push(word) unless $PokemonGlobal.dwg_used_words.include?(word)
  end

  def save_temp_data
    if !$game_temp.daily_word_game_dictionary || !$game_temp.daily_word_game_random || 
            !$game_temp.daily_word_game_daily
      $game_temp.daily_word_game_dictionary = load_data("Data/daily_word_game_dictionary.dat")
      $game_temp.daily_word_game_random = load_data("Data/daily_word_game_random.dat")
      $game_temp.daily_word_game_daily = load_data("Data/daily_word_game_daily.dat")
    end
  end

  def get_dictionary(type = "base")
    save_temp_data
    if Settings::LANGUAGES.length >= 2
      type = Settings::LANGUAGES[$PokemonSystem.language][0].downcase
    end
    type = "base" if !$game_temp.daily_word_game_dictionary[type]
    return $game_temp.daily_word_game_dictionary[type]
  end

  def get_random(type = "base")
    save_temp_data
    if Settings::LANGUAGES.length >= 2
      type = Settings::LANGUAGES[$PokemonSystem.language][0].downcase
    end
    type = "base" if !$game_temp.daily_word_game_random[type]
    return $game_temp.daily_word_game_random[type]
  end

  def get_daily(type = "base")
    save_temp_data
    if Settings::LANGUAGES.length >= 2
      type = Settings::LANGUAGES[$PokemonSystem.language][0].downcase
    end
    type = "base" if !$game_temp.daily_word_game_daily[type]
    return $game_temp.daily_word_game_daily[type]
  end
end

class PokemonGlobalMetadata
	attr_accessor :dwg_last_keyboard
	attr_accessor :dwg_used_words
	attr_accessor :dwg_daily_tracker

	def dwg_daily_tracker
		if !@dwg_daily_tracker
			now = pbGetTimeNow
			today = Time.new(now.year, now.month, now.day)
			@dwg_daily_tracker = {
				:streak => 0,
				:start => today
			} 
		end
		return @dwg_daily_tracker
	end
end

class Game_Temp
	attr_accessor :dwg_locked_letters

	def dwg_locked_letters
		@dwg_locked_letters = [] if !@dwg_locked_letters
		return @dwg_locked_letters
	end
end