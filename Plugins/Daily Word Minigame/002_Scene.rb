def pbDailyWordGame(word = nil, chances = nil, won_text = nil, lost_text = nil, retry_text = nil)
  word, status = DailyWordGame.get_daily_word if word.nil?
  if !status.nil?
    # nil = not a daily, not yet played
    # false = lost
    # true = won
    if status
      won_text ||= DailyWordGame::DAILY_DEFAULT_WON_TEXT
      pbMessage(won_text) unless won_text.strip.empty?
      return true
    elsif DailyWordGame::DAILY_ALLOW_RETRY
      retry_text ||= DailyWordGame::DAILY_DEFAULT_RETRY_TEXT
      return false unless pbConfirmMessage(retry_text)
    else
      lost_text ||= DailyWordGame::DAILY_DEFAULT_LOST_TEXT
      pbMessage(lost_text) unless lost_text.strip.empty?
      return false
    end
  end
  ret = nil
  pbFadeOutIn{
    DailyWordGame.log_used_word(word)
    scene = WordGame_Scene.new(word, chances)
    screen = WordGame_Screen.new(scene)
    ret = screen.pbStartScreen
    today = pbGetTimeNow.strftime("%Y-%m-%d")
    $PokemonGlobal.dwg_daily_tracker[today][1] = ret
    $game_temp.dwg_locked_letters = []
    if ret 
      $PokemonGlobal.dwg_daily_tracker[:streak] += 1
    elsif !DailyWordGame::DAILY_ALLOW_RETRY
      $PokemonGlobal.dwg_daily_tracker[:streak] = 0
    end
  }
  return ret
end

def pbDailyWordGameRandom(chances = nil)
	pbFadeOutIn{
    word = DailyWordGame.get_random_word
    DailyWordGame.log_used_word(word)
    scene = WordGame_Scene.new(word, chances)
    screen = WordGame_Screen.new(scene)
    ret = screen.pbStartScreen
    $game_temp.dwg_locked_letters = []
  }
  return ret
end

def pbGetDailyWordGameStreak
  now = pbGetTimeNow
  start = $PokemonGlobal.dwg_daily_tracker[:start]
  diff = ((now - start) / 86400).to_i
  yesterday = (pbGetTimeNow - 86400).strftime("%Y-%m-%d")
  if diff > 0 && (!$PokemonGlobal.dwg_daily_tracker[yesterday] || !$PokemonGlobal.dwg_daily_tracker[yesterday][1])
    $PokemonGlobal.dwg_daily_tracker[:streak] = 0
  end
  return $PokemonGlobal.dwg_daily_tracker[:streak]
end

def pbDailyWordGameLockLetter(*args)
  letter = args
  letter.each do |l|
    next if l == " "
    next if $game_temp.dwg_locked_letters.include?(l)
    $game_temp.dwg_locked_letters.push(l)
  end
end

#===============================================================================
# Word Game Scene
#===============================================================================  
class WordGame_Screen
    def initialize(scene)
        @scene = scene
    end
  
    def pbStartScreen
        @scene.pbStartScene
        ret = @scene.pbScene
        @scene.pbEndScene
        return ret
    end
end
  
class WordGame_Scene
    attr_reader :rows
    attr_reader :keyboard_x_pos
    attr_reader :keyboard_y_pos
    DEFAULT_KEYBOARDS = [
      [("QWERTYUIOP   " + "ASDFGHJKL    " + "ZXCVBNM      ").scan(/./), _INTL("QWERTY")],
      [("ABCDEFGHIJKLM" + "NOPQRSTUVWXYZ").scan(/./), _INTL("ABC")],
    ]
    COLUMNS = 13
    ROWS    = 2

    def initialize(word, chances = nil)
        @word = word.upcase
        @keyboards = []
        DailyWordGame::KEYBOARDS.each do |arr|
            next if arr[2] && !$game_switches[arr[2]]
            char = arr[0]
            name = arr[1] || ""
            @keyboards.push([char.scan(/./), name])
        end
        @keyboards = DEFAULT_KEYBOARDS.clone if @keyboards.empty?
        if !$game_temp.dwg_locked_letters.empty?
          @keyboards.each do |k|
            $game_temp.dwg_locked_letters.each do |locked|
              k[0].map! { |l| l == locked ? " " : l}
            end
          end
        end
        @keyboard_id = $PokemonGlobal.dwg_last_keyboard || 0
        @keyboard_id = 0 if !@keyboards[@keyboard_id]
        @rows = ROWS
        @characters = @word.length
        @chances = chances || DailyWordGame::DEFAULT_GUESS_CHANCES || 6
        @try = 0
        @forceword = DailyWordGame::FORCE_DICTIONARY_WORD
        @oldwords = []
        @correct_chars = []
        @misplaced_chars = []
        @incorrect_chars = []
        @typemode = ($PokemonSystem&.textinput == 1)
				if @typemode
					supported_keys = []
					@keyboards.each { |k| supported_keys += k[0]}
					@keyboards = supported_keys.uniq.sort
					@keyboards.delete(" ")
				end
    end

    def pbStartScene
      theme = DailyWordGame::THEME || "Default"
      if Essentials::VERSION.include?("20") 
        filecheck = safeExists?("Graphics/UI/Daily Word Minigame/Themes/#{theme}/")
      else
        filecheck = FileTest.exist?("Graphics/UI/Daily Word Minigame/Themes/#{theme}/")
      end
      @file_location = (filecheck ? "Graphics/UI/Daily Word Minigame/Themes/#{theme}/" : "Graphics/UI/Daily Word Minigame/Themes/Default/")
      @viewport = Viewport.new(0,0,Graphics.width,Graphics.height)
      @viewport.z = 99999
      color_bitmap = Bitmap.new(@file_location + "colors") rescue nil
      @colors = {
        :border => color_bitmap&.get_pixel(2, 2) || Color.new(0,0,0),
        :textbase => color_bitmap&.get_pixel(2, 34) || MessageConfig::DARK_TEXT_MAIN_COLOR,
        :textshadow => color_bitmap&.get_pixel(2, 66) || MessageConfig::DARK_TEXT_SHADOW_COLOR
      }
      color_bitmap&.dispose
      @sprites = {}
      @sprites["background"] = IconSprite.new(0, 0, @viewport)
      @sprites["background"].setBitmap(@file_location + "bg")
      @sprites["background"].visible = true
      @sprites["background"].z -= 1
      @sprites["keyboard"] = IconSprite.new(0, 0, @viewport)
      @sprites["keyboard"].setBitmap(@file_location + "keyboard_bg_#{@rows}")
      @sprites["keyboard"].x = (Graphics.width - @sprites["keyboard"].width) / 2
      @sprites["keyboard"].y = Graphics.height - @sprites["keyboard"].height
      @sprites["keyboard"].visible = !@typemode
      @sprites["keyboard_hints"] = BitmapSprite.new(@sprites["keyboard"].width, @sprites["keyboard"].height, @viewport)
      @sprites["keyboard_hints"].x = @sprites["keyboard"].x
      @sprites["keyboard_hints"].y = @sprites["keyboard"].y
      @sprites["keyboard_hints"].visible = !@typemode
      @sprites["keyboard_overlay"] = BitmapSprite.new(@sprites["keyboard"].width, @sprites["keyboard"].height, @viewport)
      @sprites["keyboard_overlay"].x = @sprites["keyboard"].x
      @sprites["keyboard_overlay"].y = @sprites["keyboard"].y
      @sprites["keyboard_overlay"].visible = !@typemode
      pbSetSystemFont(@sprites["keyboard_overlay"].bitmap)
      pbDrawKeyboard
      @sprites["entry_board"] = IconSprite.new(0, 0, @viewport)
      @sprites["entry_board"].setBitmap(@file_location + "board")
      @sprites["entry_board"].src_rect = Rect.new(0, 0, @characters*32, @chances*38)
      @sprites["entry_board"].x = (Graphics.width - @sprites["entry_board"].width) / 2
      @sprites["entry_board"].y = (@typemode ? (Graphics.height - @sprites["entry_board"].height) / 2 : ((Graphics.height - @sprites["entry_board"].height) / 4) - 32)
      @sprites["entry_board"].visible = true
      @sprites["entry_board_border"] = BitmapSprite.new(@sprites["entry_board"].width + 4, @sprites["entry_board"].height + 4, @viewport)
      @sprites["entry_board_border"].z = @sprites["entry_board"].z - 1
      @sprites["entry_board_border"].bitmap.fill_rect(0, 0, @sprites["entry_board_border"].width, @sprites["entry_board_border"].height, @colors[:border])
      @sprites["entry_board_border"].x = @sprites["entry_board"].x - 2
      @sprites["entry_board_border"].y = @sprites["entry_board"].y - 2
      @sprites["entry_hints"] = BitmapSprite.new(@sprites["entry_board"].width, @sprites["entry_board"].height, @viewport)
      @sprites["entry_hints"].x = @sprites["entry_board"].x
      @sprites["entry_hints"].y = @sprites["entry_board"].y
      @sprites["entry_hints"].visible = true
      @sprites["entry_overlay"] = BitmapSprite.new(@sprites["entry_board"].width, @sprites["entry_board"].height, @viewport)
      @sprites["entry_overlay"].x = @sprites["entry_board"].x
      @sprites["entry_overlay"].y = @sprites["entry_board"].y
      @sprites["entry_overlay"].visible = true
      pbSetSystemFont(@sprites["entry_overlay"].bitmap)
      if $DEBUG
        @sprites["debug_overlay"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
        pbSetSmallFont(@sprites["debug_overlay"].bitmap)
        textpos = []
        textpos.push([_INTL("Answer:"), 4, 4, 0,
                  @colors[:textbase], @colors[:textshadow]])
        textpos.push([@word, 4, 28, 0,
                  @colors[:textbase], @colors[:textshadow]])
        pbDrawTextPositions(@sprites["debug_overlay"].bitmap, textpos)
      end
      @cursorpos = 0
      if !@typemode
        @sprites["cursor"] = KeyboardCursor.new(@viewport, self, @file_location)
        @sprites["cursor"].setCursorPos(@cursorpos)
        @sprites["cursor"].visible = true
      end
      pbFadeInAndShow(@sprites) { pbUpdate }
    end

    def pbDrawKeyboard
    	return if @typemode
      old_rows = @rows
      @rows = @keyboards[@keyboard_id][0].length / COLUMNS
      if old_rows != @rows
        @sprites["keyboard"].setBitmap(@file_location + "keyboard_bg_#{@rows}")
        @sprites["keyboard"].x = (Graphics.width - @sprites["keyboard"].width) / 2
        @sprites["keyboard"].y = Graphics.height - @sprites["keyboard"].height
        @sprites["keyboard_hints"].dispose
        @sprites["keyboard_hints"] = BitmapSprite.new(@sprites["keyboard"].width, @sprites["keyboard"].height, @viewport)
        @sprites["keyboard_hints"].x = @sprites["keyboard"].x
        @sprites["keyboard_hints"].y = @sprites["keyboard"].y
        pbSetSystemFont(@sprites["keyboard_hints"].bitmap)
        @sprites["keyboard_overlay"].dispose
        @sprites["keyboard_overlay"] = BitmapSprite.new(@sprites["keyboard"].width, @sprites["keyboard"].height, @viewport)
        @sprites["keyboard_overlay"].x = @sprites["keyboard"].x
        @sprites["keyboard_overlay"].y = @sprites["keyboard"].y
        pbSetSystemFont(@sprites["keyboard_overlay"].bitmap)
      end
      pbRedrawKeyboardHints
      @sprites["keyboard_overlay"].bitmap.clear
      textpos = []
      xPos = 44
      yPos = 20
      @keyboard_x_pos = @sprites["keyboard_overlay"].x + xPos - 14
      @keyboard_y_pos = @sprites["keyboard_overlay"].y + yPos - 4
      @rows.times do |y|
        COLUMNS.times do |x|
          pos = (y * COLUMNS) + x
          textpos.push([@keyboards[@keyboard_id][0][pos] || "", xPos + (x * 32), yPos + (y * 38), 2,
                  @colors[:textbase], @colors[:textshadow]])
        end
      end
      pbDrawTextPositions(@sprites["keyboard_overlay"].bitmap, textpos)
    end

    def pbRedrawKeyboardHints
        @sprites["keyboard_hints"].bitmap.clear
        imgpos = []
        @misplaced_chars.each do |c|
            keyboard_char = @keyboards[@keyboard_id][0].index(c)
            next unless keyboard_char
            next if @correct_chars.include?(keyboard_char)
            xPos = 28 + (keyboard_char % COLUMNS) * 32
            yPos = 14 + (keyboard_char / COLUMNS) * 38
            imgpos.push([@file_location + "status", xPos, yPos, 32 * 1, 0, 32, 38])
        end
        @correct_chars.each do |c|
            keyboard_char = @keyboards[@keyboard_id][0].index(c)
            next unless keyboard_char
            xPos = 28 + (keyboard_char % COLUMNS) * 32
            yPos = 14 + (keyboard_char / COLUMNS) * 38
            imgpos.push([@file_location + "status", xPos, yPos, 32 * 2, 0, 32, 38])
        end
        @incorrect_chars.each do |c|
            keyboard_char = @keyboards[@keyboard_id][0].index(c)
            next unless keyboard_char
            xPos = 28 + (keyboard_char % COLUMNS) * 32
            yPos = 14 + (keyboard_char / COLUMNS) * 38
            imgpos.push([@file_location + "status", xPos, yPos, 32 * 0, 0, 32, 38])
        end
        pbDrawImagePositions( @sprites["keyboard_hints"].bitmap, imgpos)
    end

    def pbDrawText
      @sprites["entry_overlay"].bitmap.clear
      textpos = []
      yPos = 6
      @oldwords.each_with_index do |word, i|
        word.length.times do |w|
            textpos.push([word[w], 16 + (32 * w), 
                  yPos, 2, @colors[:textbase], @colors[:textshadow]])
        end
        yPos += 38
      end
      @current_text.length.times do |i|
        textpos.push([@current_text[i], 16 + (32 * i), 
                  yPos, 2, @colors[:textbase], @colors[:textshadow]])
      end
      pbDrawTextPositions(@sprites["entry_overlay"].bitmap, textpos)
    end

    def pbDrawHints
			@current_text.length.times do |i|
				char = @current_text[i]
				if @word[i] == char
					index = 2
					@correct_chars.push(char) unless @correct_chars.include?(char)
				elsif @word.include?(char)
					index = 1
					@misplaced_chars.push(char) unless @misplaced_chars.include?(char) || @correct_chars.include?(char)
				else
					index = 0
					@incorrect_chars.push(char) unless @incorrect_chars.include?(char)
				end
				pbDrawImagePositions( @sprites["entry_hints"].bitmap, [[@file_location + "status_board",
						32 * i, 38 * @try, 32 * index, 0, 32, 38]])
				pbWait(@wait_time)
			end
      pbRedrawKeyboardHints unless @typemode
    end
    
    def pbScene
        ret = false
        @wait_time = (Essentials::VERSION.include?("20") ? 16 : 0.4)
        @current_text = ""
				Input.text_input = @typemode
        loop do
					Graphics.update
					Input.update
					pbUpdate
					oldcursor = @cursorpos
					quit = false
					if @typemode		
						if @current_text.length > 0 && (Input.triggerex?(:BACKSPACE) || Input.repeatex?(:BACKSPACE))
							if @current_text.length > 0
								@current_text.chop! 
								pbPlayCancelSE
								pbDrawText
							end
            elsif Input.triggerex?(:BACKSPACE) && @current_text.length <= 0
              break if pbConfirmMessageSerious(_INTL("Quit?"))
						elsif (Input.triggerex?(:RETURN) || Input.triggerex?(:SPACE)) && @current_text.length >= @characters
							if @current_text == @word
								pbDrawHints
								pbSEPlay("Voltorb Flip point")
								ret = true
								pbWait(@wait_time)
								break
							elsif !@forceword || pbGetDictionaryPool.include?(@current_text)
								@oldwords.push(@current_text)
								pbDrawHints
								@current_text = ""
								pbDrawText
								@try += 1
                if @try >= @chances
                  pbSEPlay("Pkmn faint")
                  pbWait(@wait_time)
                  break
                end
							else
								pbPlayBuzzerSE
								pbMessage(_INTL("Not in word list."))
							end
						elsif Input.triggerex?(:ESCAPE) && pbConfirmMessageSerious(_INTL("Quit?"))
							break
						end
						Input.gets.each_char do |c|
							break if @current_text.length >= @characters
							c.upcase!
							if @keyboards.include?(c)
								@current_text += c
								pbPlayDecisionSE
								pbDrawText
              elsif $game_temp.dwg_locked_letters.include?(c)
                pbSEStop
                pbPlayBuzzerSE
							end
						end
					else
						if Input.trigger?(Input::USE) && @current_text.length < @characters
							c = @keyboards[@keyboard_id][0][@cursorpos]
							unless [""," "].include?(c)
								@current_text += c 
								pbPlayDecisionSE
								pbDrawText
							end
							if @current_text.length >= @characters
								if @current_text == @word
									pbWait(@wait_time)
									pbDrawHints
									pbSEPlay("Voltorb Flip point")
									ret = true
									pbWait(@wait_time)
									break
								elsif !@forceword || pbGetDictionaryPool.include?(@current_text)
									@oldwords.push(@current_text)
									pbWait(@wait_time)
									pbDrawHints
									@current_text = ""
									pbDrawText
									@try += 1
                  if @try >= @chances
                    pbSEPlay("Pkmn faint")
									  pbWait(@wait_time)
                    break
                  end
								else
									pbPlayBuzzerSE
									pbMessage(_INTL("Not in word list."))
								end
							end
						elsif Input.trigger?(Input::BACK)
							if @current_text.length > 0
								@current_text.chop! 
								pbPlayCancelSE
								pbDrawText
							elsif pbConfirmMessageSerious(_INTL("Quit?"))
								break
							end
						elsif Input.repeat?(Input::UP)
							@cursorpos -= COLUMNS
							@cursorpos += COLUMNS * @rows if @cursorpos < 0
						elsif Input.repeat?(Input::DOWN)
							@cursorpos += COLUMNS
							@cursorpos -= COLUMNS * @rows if @cursorpos >= @keyboards[@keyboard_id][0].length
						elsif Input.repeat?(Input::LEFT)
							if @cursorpos % COLUMNS != 0
								@cursorpos -= 1
							else
								@cursorpos += COLUMNS - 1
							end
						elsif Input.repeat?(Input::RIGHT)
							if (@cursorpos + 1) % COLUMNS != 0
								@cursorpos += 1
							else
								@cursorpos -= COLUMNS - 1
							end
						elsif Input.trigger?(Input::JUMPUP) && @keyboards.length > 1
							@keyboard_id -= 1
							@keyboard_id = @keyboards.length - 1 if @keyboard_id < 0
							$PokemonGlobal.dwg_last_keyboard = @keyboard_id
							@cursorpos = 0
							pbDrawKeyboard
						elsif Input.trigger?(Input::JUMPDOWN) && @keyboards.length > 1
							@keyboard_id += 1
							@keyboard_id = 0 if @keyboard_id >= @keyboards.length
							$PokemonGlobal.dwg_last_keyboard = @keyboard_id
							@cursorpos = 0
							pbDrawKeyboard
						end
						if oldcursor != @cursorpos
							@sprites["cursor"].setCursorPos(@cursorpos)
							pbPlayCursorSE
						end
					end
        end
				Input.text_input = false
        return ret
    end

    def pbGetDictionaryPool
        DailyWordGame.get_dictionary
    end
    
    def pbEndScene
        pbFadeOutAndHide(@sprites) { pbUpdate }
        Graphics.update
        Input.update
        pbDisposeSpriteHash(@sprites)
        @viewport.dispose
    end
  
    def pbUpdate
        pbUpdateSpriteHash(@sprites)
    end

    class KeyboardCursor
      def initialize(viewport, scene, filepath)
        @scene = scene
        @sprite = Sprite.new(viewport)
        @cursor = AnimatedBitmap.new(filepath +"cursor")
        @cursorPos = 0
        updateInternal
      end

      def setCursorPos(value)
        @cursorPos = value
        updateCursorPos
      end

      def updateCursorPos
        rows = @scene.rows
        xPos = @scene.keyboard_x_pos - 2
        yPos = @scene.keyboard_y_pos - 2
        value = @cursorPos
        @sprite.x = xPos + (32 * (value % WordGame_Scene::COLUMNS))
        @sprite.y = yPos + (38 * (value / WordGame_Scene::COLUMNS))
      end

      def visible=(value)
        @sprite.visible = value
      end

      def visible
        @sprite.visible
      end

      def color=(value)
        @sprite.color = value
      end

      def color
        @sprite.color
      end

      def disposed?
        @sprite.disposed?
      end

      def updateInternal
        @cursor.update
        updateCursorPos
        @sprite.bitmap = @cursor.bitmap
      end

      def update
        updateInternal
      end

      def dispose
        @cursor.dispose
        @sprite.dispose
      end
    end

end