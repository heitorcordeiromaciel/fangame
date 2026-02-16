module UnrealTime
  # Set false to disable this system (returns Time.now)
  ENABLED = true

  # Time proportion here. 
  # So if it is 100, one second in real time will be 100 seconds in game.
  # If it is 60, one second in real time will be one minute in game.
  # Scarlet/Violet uses 50 (72 real life minutes per game day).
  PROPORTION = 50

  # Starting on Essentials v17, the map tone only try to refresh tone each 30 
  # real time seconds. 
  # If this variable number isn't -1, the game use this number instead of 30.
  # When time is changed with advance_to or add_seconds (and others), the tone
  # refreshes.
  TONE_CHECK_INTERVAL = 5.0

  # Make this true to time only pass at field (Scene_Map) 
  # A note to scripters: To make time pass on other scenes, put line
  # '$PokemonGlobal.addNewFrameCount' near to line 'Graphics.update'
  TIME_STOPS = true 

  # Make this true to time pass in battle, during turns and command selection.
  # This won't affect the Pokémon and Bag submenus.
  # Only works if TIME_STOPS=true.
  BATTLE_PASS = true

  # Make this true to time pass when the Dialog box or the main menu are open.
  # This won't affect the submenus like Pokémon and Bag.
  # Only works if TIME_STOPS=true.
  TALK_PASS = true

  # Choose switch number that when true the time won't pass (or -1 to cancel). 
  # Only works if TIME_STOPS=true.
  SWITCH_STOPS = -1

  # Choose variable(s) number(s) that can hold time passage (or -1 to cancel).
  # Look at description for more details.
  EXTRA_SECONDS=-1
  EXTRA_DAYS=-1

  module_function

  # Initial date. In sequence: Year, month, day, hour and minutes.
  # Method UnrealTime.reset resets time back to this time.
  def initial_date
    return Time.local(2000,1,1, 12,0)
  end

  # Advance to next time. If time already passed, advance 
  # into the time on the next day.
  # Hour is 0..23
  def advance_to(hour,min=0,sec=0) 
    if hour < 0 || hour > 23
      raise RangeError, "hour is #{hour}, should be 0..23"
    end
    day_seconds = 60*60*24
    seconds_now = pbGetTimeNow.hour*60*60+pbGetTimeNow.min*60+pbGetTimeNow.sec
    target_seconds = hour*60*60+min*60+sec
    seconds_added = target_seconds-seconds_now
    seconds_added += day_seconds if seconds_added<0
    add_seconds(seconds_added)
    PBDayNight.sheduleToneRefresh
  end

  # Resets time to initial_date.
  def reset
    raise "Method doesn't work when TIME_STOPS is false!" if !TIME_STOPS
    $game_variables[EXTRA_SECONDS]=0 if EXTRA_DAYS>0
    $game_variables[EXTRA_DAYS]=0 if EXTRA_DAYS>0
    $PokemonGlobal.newSecondCount=0
    $PokemonGlobal.extraYears=0
    PBDayNight.sheduleToneRefresh
  end

  # Does the same thing as EXTRA_SECONDS variable.
  def add_seconds(seconds)
    raise "Method doesn't work when TIME_STOPS is false!" if !TIME_STOPS
    $PokemonGlobal.newSecondCount+=seconds/PROPORTION.to_f
    PBDayNight.sheduleToneRefresh
  end

  def add_minutes(minutes)
    add_seconds(60*minutes)
  end

  def add_hours(hours)
    add_minutes(60*hours)
  end

  def add_days(days)
    add_hours(24*days)
  end

  def time_now
    day_seconds = 60*60*24
    if TIME_STOPS
      # Sum the extra values to newSecondCount
      if EXTRA_SECONDS > 0
        add_seconds(pbGet(EXTRA_SECONDS))
        $game_variables[EXTRA_SECONDS] = 0
      end  
      if EXTRA_DAYS > 0
        add_seconds(day_seconds*pbGet(EXTRA_DAYS))
        $game_variables[EXTRA_DAYS] = 0
      end
    elsif EXTRA_SECONDS > 0 && EXTRA_DAYS > 0
      # Checks to regulate the max/min values at EXTRA_SECONDS
      while pbGet(EXTRA_SECONDS) >= day_seconds
        $game_variables[EXTRA_SECONDS] -= day_seconds
        $game_variables[EXTRA_DAYS] += 1
      end
      while pbGet(EXTRA_SECONDS) <= -day_seconds
        $game_variables[EXTRA_SECONDS] += day_seconds
        $game_variables[EXTRA_DAYS] -= 1
      end  
    end  
    start_time = initial_date
    time_played = TIME_STOPS ? $PokemonGlobal.newSecondCount : Bridge.play_time
    time_played = time_played*PROPORTION
    time_jumped = 0
    time_jumped += pbGet(EXTRA_SECONDS) if EXTRA_SECONDS > -1 
    time_jumped += pbGet(EXTRA_DAYS)*day_seconds if EXTRA_DAYS > -1 
    time_ret = 0
    # Before Essentials V19, there is a year limit. To prevent crashes due to
    # this limit, every time that you reach in year 2036 the system will
    # subtract 4 years (to works with leap year) from your date and sum in 
    # $PokemonGlobal.extraYears. You can sum your actual year with this 
    # extraYears when displaying years.
    loop do
      time_fix = 0
      time_fix = $PokemonGlobal.extraYears*day_seconds*(365*4+1)/4 if $PokemonGlobal.extraYears!=0
      time_ret = start_time + (time_played+time_jumped-time_fix)
      break if !NEED_32_BIT_FIX || time_ret.year<2036
      $PokemonGlobal.extraYears+=4
    end
    return time_ret
  end
  
  NEED_32_BIT_FIX = [''].pack('p').size <= 4

  # Essentials multiversion layer
  module Bridge
    module_function

    def major_version
      ret = 0
      if defined?(Essentials)
        ret = Essentials::VERSION.split(".")[0].to_i
      elsif defined?(ESSENTIALS_VERSION)
        ret = ESSENTIALS_VERSION.split(".")[0].to_i
      elsif defined?(ESSENTIALSVERSION)
        ret = ESSENTIALSVERSION.split(".")[0].to_i
      end
      return ret
    end

    MAJOR_VERSION = major_version

    def delta
      return 0.025 if MAJOR_VERSION < 21
      return Graphics.delta
    end

    def play_time
      return Graphics.frame_count/Graphics.frame_rate.to_f if MAJOR_VERSION < 21
      return $stats.play_time
    end

    def time_shading
      return case MAJOR_VERSION
        when 0..17; ENABLESHADING
        when 18;    TIME_SHADING
        else        Settings::TIME_SHADING
      end
    end
  end
end

# Essentials V18 and lower compatibility
module PBDayNight
  class << self
    if method_defined?(:getTone) && UnrealTime::TONE_CHECK_INTERVAL > 0
      def getTone
        @cachedTone = Tone.new(0,0,0) if !@cachedTone
        return @cachedTone if !UnrealTime::Bridge.time_shading
        toneNeedUpdate = (!@dayNightToneLastUpdate || 
          Graphics.frame_count-@dayNightToneLastUpdate >=
          Graphics.frame_rate*UnrealTime::TONE_CHECK_INTERVAL
        )
        if toneNeedUpdate
          getToneInternal
          @dayNightToneLastUpdate = Graphics.frame_count
        end
        return @cachedTone
      end
    end

    # Shedule a tone refresh on the next try (probably next frame)
    def sheduleToneRefresh
      @dayNightToneLastUpdate = nil
    end
  end
end

def pbGetTimeNow
  return $PokemonGlobal && UnrealTime::ENABLED ? UnrealTime.time_now : Time.now
end

if UnrealTime::ENABLED
  class PokemonGlobalMetadata
    attr_writer :newSecondCount
    attr_writer :extraYears 
    
    def addNewFrameCount
      return if UnrealTime::SWITCH_STOPS>0 && $game_switches[UnrealTime::SWITCH_STOPS]
      self.newSecondCount+=UnrealTime::Bridge.delta
    end
    
    def newSecondCount
      @newSecondCount = 0.0 if !@newSecondCount
      return @newSecondCount
    end
    
    def extraYears
      @extraYears = 0 if !@extraYears
      return @extraYears
    end
  end  

  if UnrealTime::TIME_STOPS  
    class Scene_Map
      alias :updateold :update
      def update
        $PokemonGlobal.addNewFrameCount
        updateold
      end
    
      if UnrealTime::TALK_PASS  
        alias :miniupdateold :miniupdate
        def miniupdate
          $PokemonGlobal.addNewFrameCount 
          miniupdateold
        end
      end
    end  
  
  if UnrealTime::BATTLE_PASS
	  PokeBattle_Scene = Battle::Scene if !defined?(PokeBattle_Scene)
      class PokeBattle_Scene
        alias :pbGraphicsUpdateold :pbGraphicsUpdate
        def pbGraphicsUpdate
          $PokemonGlobal.addNewFrameCount 
          pbGraphicsUpdateold
        end
      end
    end
  end
end