#===============================================================================
# Medal Box UI
#===============================================================================
class PokemonMedalBox_Scene
  VISIBLE_ROWS = 5
  VISIBLE_COLS = 3
  PAGE_SIZE    = VISIBLE_ROWS * VISIBLE_COLS

  BASE_X = [14, 62, 14, 62, 14]
  BASE_Y = [8, 72, 136, 200, 264]
  COL_OFFSET = 160
  
  CURSOR_OFFSET_X = -12
  CURSOR_OFFSET_Y = -6
  
  COUNT_X = 322
  COUNT_Y = 354

  NAME_X = 24
  NAME_Y = 354

  NUMBER_X = [98, 2, 98, 2, 98]
  NUMBER_Y = [34, 98, 162, 226, 290]

  COLUMN_OFFSET = 160
  NUMBER_BG_Y_OFFSET = -12

  MAX_SPARKLES     = 3
  SPARKLE_FRAMES   = 6
  SPARKLE_SIZE     = 34
  SPARKLE_INTERVAL = 15   # more frequent
  SPARKLE_CHANCE   = 6    # 1 in 6
  SPARKLE_SPEED    = 7    # higher = slower animation
  def pbStartScene
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @sprites = {}

    # Background
    @sprites["background"] = IconSprite.new(0, 0, @viewport)
    @sprites["background"].setBitmap("Graphics/UI/Medal Box/Medals_BG")

    # Overlay for text
    @sprites["overlay"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    @overlay = @sprites["overlay"].bitmap
    pbSetSystemFont(@overlay)

    # Cursor
    @sprites["cursor"] = IconSprite.new(0, 0, @viewport)
    @sprites["cursor"].setBitmap("Graphics/UI/Medal Box/cursor")

    # Medal sprites (15 slots)
    @medal_sprites = []
    @number_sprites = []
    @number_overlays = []
    #PAGE_SIZE.times do |i|
    #  sprite = IconSprite.new(0, 0, @viewport)
    #  sprite.visible = false
    #  @medal_sprites << sprite
    #end
    PAGE_SIZE.times do |i|
      sprite = Sprite.new(@viewport)
      sprite.visible = false
      @medal_sprites << sprite
      @sprites["medal#{i}"] = sprite

        # Background sprite (numberSprite.png)
      bg = Sprite.new(@viewport)
      bg.bitmap = Bitmap.new("Graphics/UI/Medal Box/numberSprite")
      bg.visible = false
      @number_sprites << bg
      @sprites["number_bg_#{i}"] = bg

        # Text overlay
      overlay = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
      overlay.visible = false
      @number_overlays << overlay
      @sprites["number_text_#{i}"] = overlay
    end

        # Sparkle sprite
    @sparkles = []

  MAX_SPARKLES.times do |i|
    sp = Sprite.new(@viewport)
    sp.visible = false
    sp.z = 10_000
    sp.instance_variable_set(:@timer, 0)
    @sparkles << sp
    @sprites["sparkle_#{i}"] = sp
  end

  @sparkle_wait = 0
    # State
    @all_medals = GameData::Medal.keys
    @page_index = 0
    @cursor_row = 0
    @cursor_col = 0

    refresh
    pbFadeInAndShow(@sprites) { pbUpdate }
  end

  #-----------------------------------------------------------------------------

  def pbUpdate
    pbUpdateSpriteHash(@sprites)
    update_sparkles
  end

  #-----------------------------------------------------------------------------
  
  def update_sparkles
    # Update existing sparkles
    @sparkles.each do |sp|
      next if !sp.visible

      sp.instance_variable_set(
        :@timer,
        sp.instance_variable_get(:@timer) + 1
      )

      frame = sp.instance_variable_get(:@timer) / SPARKLE_SPEED
      if frame >= SPARKLE_FRAMES
        sp.visible = false
      else
        sp.src_rect.set(
          frame * SPARKLE_SIZE, 0,
        SPARKLE_SIZE, SPARKLE_SIZE
        )
      end
    end

    # Spawn logic
    @sparkle_wait += 1
    return if @sparkle_wait < SPARKLE_INTERVAL
    @sparkle_wait = 0

    return if rand(SPARKLE_CHANCE) != 0

    spawn_sparkle
  end

  def spawn_sparkle
    sp = @sparkles.find { |s| !s.visible }
    return if !sp   # all sparkles in use

    slots = (0...PAGE_SIZE).to_a.shuffle
    slots.each do |i|
      medal_index = (@page_index * PAGE_SIZE) + i
      next if medal_index >= @all_medals.length

      medal_id = @all_medals[medal_index].to_sym
      next if !MedalSystem.received?(medal_id)

      medal_sprite = @medal_sprites[i]
      next if !medal_sprite.visible

      sheet =
        rand(2) == 0 ?
        "Graphics/UI/Medal Box/SPARKLE" :
        "Graphics/UI/Medal Box/SPARKLE2"

      sp.bitmap&.dispose
      sp.bitmap = Bitmap.new(sheet)
      sp.src_rect.set(0, 0, SPARKLE_SIZE, SPARKLE_SIZE)

      if rand(2) == 0
        sp.x = medal_sprite.x
        sp.y = medal_sprite.y
      else
        sp.x = medal_sprite.x + 64 - SPARKLE_SIZE
        sp.y = medal_sprite.y + 64 - SPARKLE_SIZE
      end

      sp.instance_variable_set(:@timer, 0)
      sp.visible = true
      return
    end
  end

  #-----------------------------------------------------------------------------

  def pbMain
    loop do
      Graphics.update
      Input.update
      pbUpdate

      if Input.repeat?(Input::UP)
        @cursor_row = (@cursor_row - 1) % VISIBLE_ROWS
        pbPlayCursorSE
		refresh
      elsif Input.repeat?(Input::DOWN)
        @cursor_row = (@cursor_row + 1) % VISIBLE_ROWS
        pbPlayCursorSE
        refresh
      elsif Input.repeat?(Input::LEFT)
        move_left
      elsif Input.repeat?(Input::RIGHT)
        move_right
      elsif Input.trigger?(Input::USE)
        pbPlayDecisionSE
        
        index =
        (@page_index * PAGE_SIZE) +
        (@cursor_col * VISIBLE_ROWS) +
        @cursor_row

        next if index >= @all_medals.length

        pbPlayDecisionSE

        pbFadeOutIn do
          scene = PokemonMedalDetails_Scene.new(@all_medals, index)
          scene.pbStartScene
          final_index = scene.pbMain
          scene.pbEndScene

          # ← synchronize cursor AFTER returning
          if final_index
            @page_index  = final_index / PAGE_SIZE
            local        = final_index % PAGE_SIZE
            @cursor_col  = local / VISIBLE_ROWS
            @cursor_row  = local % VISIBLE_ROWS
          end
        end
      refresh
      elsif Input.trigger?(Input::BACK)
        pbPlayCancelSE
        break
      end
    end
  end

  #-----------------------------------------------------------------------------
  # Navigation
  #-----------------------------------------------------------------------------

  def move_left
    if @cursor_col > 0
      @cursor_col -= 1
    elsif @page_index > 0
      @page_index -= 1
    end
    pbPlayCursorSE
    refresh
  end

  def move_right
    max_page = (@all_medals.length - 1) / PAGE_SIZE
    if @cursor_col < VISIBLE_COLS - 1
      @cursor_col += 1
    elsif @page_index < max_page
      @page_index += 1
    end
    pbPlayCursorSE
    refresh
  end

  #-----------------------------------------------------------------------------
  # Refresh logic
  #-----------------------------------------------------------------------------

  def refresh
    refresh_medals
    refresh_cursor
    refresh_name
	  refresh_count
    @sparkles.each { |s| s.visible = false }
  end

  def refresh_medals
    @medal_sprites.each { |s| s.visible = false }
    @number_sprites.each { |s| s.visible = false }
    @number_overlays.each { |o| o.visible = false; o.bitmap.clear }
    start_index = @page_index * PAGE_SIZE

    PAGE_SIZE.times do |i|
      medal_index = start_index + i
      sprite = @medal_sprites[i]

      if medal_index >= @all_medals.length
        sprite.visible = false
        next
      end

      medal_id = @all_medals[medal_index].to_sym
	  medal = GameData::Medal.get(medal_id)
	  #return if !medal
      row = i % VISIBLE_ROWS
      col = i / VISIBLE_ROWS

      x = BASE_X[row] + (col * COL_OFFSET)
      y = BASE_Y[row]

      sprite.x = x
      sprite.y = y

      if MedalSystem.received?(medal.id)
        icon = medal.icon || "BASICMEDAL"
        sprite.bitmap&.dispose
        sprite.bitmap = Bitmap.new("Graphics/UI/Medal Box/Medals/#{icon}")
        sprite.visible = true

      elsif MedalSystem.condition_unlocked?(medal)
        sprite.bitmap&.dispose
        sprite.bitmap = Bitmap.new("Graphics/UI/Medal Box/Medals/HINTMEDAL")
        sprite.visible = true

      else
        sprite.bitmap&.dispose
        sprite.bitmap = Bitmap.new("Graphics/UI/Medal Box/Medals/LOCKEDMEDAL")
        sprite.visible = true
        #sprite.visible = false
      end

      #---------------------------------------------------------
      # Medal number
      #---------------------------------------------------------
      number = format("%03d", medal_index + 1)

      num_x = NUMBER_X[row] + (col * COLUMN_OFFSET)
      num_y = NUMBER_Y[row]

      # Background sprite
      bg = @number_sprites[i]
      bg.x = num_x
      bg.y = num_y + NUMBER_BG_Y_OFFSET
      bg.visible = true

      # Text overlay
      overlay = @number_overlays[i]
      pbSetSystemFont(overlay.bitmap)

      color =
        if MedalSystem.received?(medal.id)
          Color.new(203, 180, 56)   # Yellow
        else
          Color.new(98, 105, 63)    # Dark green
        end
      shadow =
        if MedalSystem.received?(medal.id)
          Color.new(56, 53, 20)   # Yellow
        else
          Color.new(66, 73, 55)    # Dark green
        end
      pbDrawTextPositions(overlay.bitmap, [
        [number, num_x, num_y, :left, color, shadow]
      ])

      overlay.visible = true
    end
  end

  def refresh_cursor
    index = @cursor_col * VISIBLE_ROWS + @cursor_row
    sprite = @medal_sprites[index]

    @sprites["cursor"].x = sprite.x + CURSOR_OFFSET_X
    @sprites["cursor"].y = sprite.y + CURSOR_OFFSET_Y
  end

  def refresh_name
    @overlay.clear
    pbSetSystemFont(@overlay)

    medal = selected_medal
    return if !medal

    text =
      if MedalSystem.received?(medal.id)
        medal.name
      else
        "???"
      end

    pbDrawTextPositions(@overlay, [
      [text, NAME_X, NAME_Y, :left,
       Color.new(255, 255, 255), Color.new(0, 0, 0)]
    ])
  end
  
  def refresh_count
	total    = @all_medals.length
	received = MedalSystem.count

	text = sprintf("%02d/%02d", received, total)

	pbDrawTextPositions(@overlay, [
		[text, COUNT_X, COUNT_Y, :left,
		Color.new(255, 255, 255), Color.new(0, 0, 0)]
	])
  end

  #-----------------------------------------------------------------------------
  # Helpers
  #-----------------------------------------------------------------------------

  def selected_medal
    index = (@page_index * PAGE_SIZE) +
            (@cursor_col * VISIBLE_ROWS) +
            @cursor_row
    return nil if index >= @all_medals.length
    medal_id = @all_medals[index].to_sym
	return GameData::Medal.try_get(medal_id)
  end

  #-----------------------------------------------------------------------------

  def pbEndScene
    pbFadeOutAndHide(@sprites) { pbUpdate }
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
  end
end
