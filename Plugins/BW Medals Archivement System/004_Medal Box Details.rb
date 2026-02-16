class PokemonMedalDetails_Scene
  def initialize(medals, start_index = 0)
    @medals = medals
    @index  = start_index
  end
  
  def pbUpdate
	  pbUpdateSpriteHash(@sprites)
    update_sparkle
    update_shine
    update_moving_background
  end

  SPARKLE_FRAME_SIZE = 34
  SPARKLE_FRAMES     = 6
  SPARKLE_SPEED      = 8    # slower animation
  SPARKLE_INTERVAL   = 30   # attempt every ~0.5s
  SPARKLE_CHANCE     = 3    # 1 in 3 chance per attempt

  #===============================================================================
  # Rarity shine configuration
  #===============================================================================
  RARITY_SHINES = {
    :LEGENDARY => {
      sheet: "Graphics/UI/Medal Box/SHINE_Legendary",
      frame_width: 96,
      frame_height: 96,
      frames: 50,
      speed: 4,              # lower = faster
      name_color: Color.new(248, 216, 88),  # gold
      sfx: "Shiny sparkle"
    }
  }

  BG_SCROLL_SPEED_X = 0.25
  BG_SCROLL_SPEED_Y = 0.25

  BG_RESET_X = -(1024 - Graphics.width)
  BG_RESET_Y = -(768 - Graphics.height)

  def pbStartScene
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999

    @sprites = {}

    # Moving background (behind everything)
    @sprites["bg_moving"] = Sprite.new(@viewport)
    @sprites["bg_moving"].bitmap =
    Bitmap.new("Graphics/UI/Medal Box/Medals_DESC_BG_moving")
    @sprites["bg_moving"].z = -15
    @sprites["bg_moving"].ox = 0
    @sprites["bg_moving"].oy = 0
    @bg_scroll_x = 0
    @bg_scroll_y = 0

    # Background
    @sprites["bg"] = Sprite.new(@viewport)
    @sprites["bg"].bitmap =
      Bitmap.new("Graphics/UI/Medal Box/Medals_DESC_BG")
    @sprites["bg"].z = -1

    # Medal icon
    @sprites["icon"] = Sprite.new(@viewport)
	  @sprites["icon"].x = 16
	  @sprites["icon"].y = 96
    @sprites["icon"].z = 5
	  @sprites["icon"].visible = false

    # Sparkle sprite
    @sparkle = Sprite.new(@viewport)
    @sparkle.visible = false
    @sparkle.z = 10_000
    @sparkle_timer = 0
    @sparkle_wait  = 0 
    @sprites["sparkle"] = @sparkle

    # Legendary shine sprite
    @shine = Sprite.new(@viewport)
    @shine.visible = false
    @shine.z = 9_000
    @shine_frame = 0
    @shine_timer = 0
    @shine_played = false
    @sprites["shine"] = @shine  

    # Text overlay
    @sprites["overlay"] = BitmapSprite.new(
      Graphics.width, Graphics.height, @viewport
    )

    pbSetSystemFont(@sprites["overlay"].bitmap)

    refresh
    pbFadeInAndShow(@sprites) { pbUpdate }
  end

  def pbMain
    loop do
      Graphics.update
      Input.update
      pbUpdate

      if Input.trigger?(Input::UP)
        @index = (@index - 1) % @medals.length
        pbPlayCursorSE
        refresh
      elsif Input.trigger?(Input::DOWN)
        @index = (@index + 1) % @medals.length
        pbPlayCursorSE
        refresh
      elsif Input.trigger?(Input::BACK)
        pbPlayCancelSE
        break
      end
    end

    pbEndScene
  end

  def update_moving_background
    bg = @sprites["bg_moving"]
    return if !bg || bg.disposed?

    speed = 0.25   # subtle, smooth

    @bg_scroll_x += speed
    @bg_scroll_y += speed

    # Loop when reaching the edge
    if @bg_scroll_x >= (bg.bitmap.width - Graphics.width)
      @bg_scroll_x = 0
    end

    if @bg_scroll_y >= (bg.bitmap.height - Graphics.height)
      @bg_scroll_y = 0
    end

    bg.ox = @bg_scroll_x
    bg.oy = @bg_scroll_y
  end

  def update_sparkle
      return if !@sprites
    return if !@sprites["icon"]
    return if !@sparkle
    return if @sparkle.disposed?
    return if @sprites["icon"].disposed?
    medal_sprite = @sprites["icon"]
    return if !medal_sprite.visible

    medal_id = @medals[@index].to_sym
    return if !MedalSystem.received?(medal_id)

    #---------------------------------------------------------
    # Animate existing sparkle
    #---------------------------------------------------------
    if @sparkle.visible
      @sparkle_timer += 1
      frame = @sparkle_timer / SPARKLE_SPEED

      if frame >= SPARKLE_FRAMES
        @sparkle.visible = false
      else
        @sparkle.src_rect.set(
          frame * SPARKLE_FRAME_SIZE, 0,
          SPARKLE_FRAME_SIZE, SPARKLE_FRAME_SIZE
        )
      end
      return
    end

    #---------------------------------------------------------
    # Try to spawn new sparkle
    #---------------------------------------------------------
    @sparkle_wait += 1
    return if @sparkle_wait < SPARKLE_INTERVAL
    @sparkle_wait = 0
    return if rand(SPARKLE_CHANCE) != 0

    spawn_sparkle
  end

  def spawn_sparkle
    medal_sprite = @sprites["icon"]

    sheet =
      rand(2) == 0 ?
      "Graphics/UI/Medal Box/SPARKLE" :
      "Graphics/UI/Medal Box/SPARKLE2"

    @sparkle.bitmap&.dispose
    @sparkle.bitmap = Bitmap.new(sheet)
    @sparkle.src_rect.set(0, 0, SPARKLE_FRAME_SIZE, SPARKLE_FRAME_SIZE)

    # Choose corner
    if rand(2) == 0
      @sparkle.x = medal_sprite.x
      @sparkle.y = medal_sprite.y
    else
      @sparkle.x = medal_sprite.x + 64 - SPARKLE_FRAME_SIZE
      @sparkle.y = medal_sprite.y + 64 - SPARKLE_FRAME_SIZE
    end

    @sparkle_timer = 0
    @sparkle.visible = true
  end

  #---------------------------------------------------------
  # Shine for legendary medals
  #---------------------------------------------------------
  def update_shine
    return if !@shine
    return if @shine.disposed?
    return if !@shine.visible
    return if !@current_shine_config

    config = @current_shine_config

    @shine_timer += 1
    return if @shine_timer < config[:speed]
    @shine_timer = 0

    @shine_frame += 1

    if @shine_frame >= config[:frames]
      @shine.visible = false
      return
    end

    @shine.src_rect.set(
      @shine_frame * config[:frame_width], 0,
      config[:frame_width], config[:frame_height]
    )
  end

  def try_play_shine(medal)
    return if @shine_played
    return if !MedalSystem.received?(medal.id)

    rarity = medal.rarity&.to_sym
    #puts "[DEBUG] Medal #{medal.id} has rarity #{rarity.inspect}"
    config = RARITY_SHINES[rarity]
    return if !config

    @current_shine_config = config

    @shine.bitmap&.dispose
    @shine.bitmap = Bitmap.new(config[:sheet])
    @shine.src_rect.set(
      0, 0, config[:frame_width], config[:frame_height]
    )

    icon = @sprites["icon"]
    @shine.x = 0#icon.x
    @shine.y = 80#icon.y

    @shine_frame  = 0
    @shine_timer  = 0
    @shine.visible = true
    @shine_played  = true

    pbSEPlay(config[:sfx]) if config[:sfx]
  end

  #---------------------------------------------------------
  #---------------------------------------------------------
  def refresh
    @sparkle.visible = false
    @sparkle_timer  = 0
    @sparkle_wait   = 0
    overlay = @sprites["overlay"].bitmap
    overlay.clear

    @shine.visible = false
    @shine_played = false
    @current_shine_config = nil

    medal_id = @medals[@index].to_sym
    medal    = GameData::Medal.get(medal_id)

    received  = MedalSystem.received?(medal.id)
    unlocked  = MedalSystem.condition_unlocked?(medal)

    white = Color.new(248, 248, 248)
    gray  = Color.new(160, 160, 160)

    #---------------------------------------------------------
    # Static text
    #---------------------------------------------------------
    pbDrawTextPositions(overlay, [
      ["Pokemon Medal Rally", 10, 20, :left, white, Color.new(0,0,0)],
      ["Medals Earned:",      260, 62, :left, white, Color.new(0,0,0)],
      ["Date Earned:",        96, 174, :left, white, Color.new(0,0,0)]
    ])
	
	index_text = format("%03d", @index + 1)

	pbDrawTextPositions(@sprites["overlay"].bitmap, [
		[index_text, 244, 102, :left,
		white = Color.new(248, 248, 248), Color.new(0,0,0)]
	])

    #---------------------------------------------------------
    # Medals earned count
    #---------------------------------------------------------
    earned_count = @medals.count { |id| MedalSystem.received?(id) }
    pbDrawTextPositions(overlay, [
      [earned_count.to_s, 420, 62, :left, white, Color.new(0,0,0)]
    ])

    #---------------------------------------------------------
    # Medal icon
    #---------------------------------------------------------
	
	def set_icon(sprite, icon_name)
		sprite.bitmap&.dispose
		sprite.bitmap = Bitmap.new("Graphics/UI/Medal Box/Medals/#{icon_name}")
		sprite.visible = true
	end
	
    icon_sprite = @sprites["icon"]
    icon_sprite.visible = false

    if received
      set_icon(icon_sprite, medal.icon || "BASICMEDAL")
      try_play_shine(medal)
    elsif unlocked
      set_icon(icon_sprite, "HINTMEDAL")
    end

    #---------------------------------------------------------
    # "Current Medal:" label
    #---------------------------------------------------------
    pbDrawTextPositions(overlay, [
      ["Current Medal:", 92, 102, :left,
        received ? white : gray, Color.new(0,0,0)]
    ])

    #---------------------------------------------------------
    # Medal name
    #---------------------------------------------------------
    name_color = Color.new(248, 248, 248)

    if received && medal.rarity&.to_sym == :LEGENDARY
      name_color = RARITY_SHINES[:LEGENDARY][:name_color]
    end

    name_text = received ? medal.name : "???"

    pbDrawTextPositions(overlay, [
      [name_text, 92, 134, :left, name_color, Color.new(0,0,0)]
  ])

    #---------------------------------------------------------
    # Date earned (placeholder)
    #---------------------------------------------------------
	if received
		date = MedalSystem.time_received_formatted(medal.id) || "—"
		pbDrawTextPositions(overlay, [
		[date, 306, 174, :left,
		Color.new(248,248,248), Color.new(0,0,0)]
		])
	else
		pbDrawTextPositions(overlay, [
		["---", 306, 174, :left, white, Color.new(0,0,0)]
		])
	end

    #---------------------------------------------------------
    # Description / tip
    #---------------------------------------------------------
    text =
      if received
        medal.description
      elsif unlocked
        medal.tip
      else
        medal.tiplocked || "Secret."
      end

    draw_wrapped_text(overlay, text, 32, 222, 440)
  end
  
  def wrap_text(text, max_width)
  return [""] if !text || text.empty?

  temp_bitmap = Bitmap.new(1, 1)
  pbSetSystemFont(temp_bitmap)

  words = text.split(" ")
  lines = [""]

  words.each do |w|
    test_line =
      lines.last.empty? ? w : "#{lines.last} #{w}"

    if temp_bitmap.text_size(test_line).width > max_width
      lines << w
    else
      lines[-1] = test_line
    end
  end

  temp_bitmap.dispose
  return lines
end

  TEXT_BOX_WIDTH  = 442
  TEXT_BOX_HEIGHT = 96
  TEXT_LINE_HEIGHT = 24
  TEXT_MAX_LINES = TEXT_BOX_HEIGHT / TEXT_LINE_HEIGHT
  
  def draw_wrapped_text(bitmap, text, x, y, width)
  return if !text || text.empty?

  lines = wrap_text(text, width)

  # Clamp to box height
  lines = lines.first(TEXT_MAX_LINES)

  lines.each_with_index do |line, i|
    pbDrawTextPositions(bitmap, [
      [line, x, y + (i * TEXT_LINE_HEIGHT), :left,
       Color.new(248, 248, 248), Color.new(0, 0, 0)]
    ])
  end
end
  
  def pbEndScene
    pbFadeOutAndHide(@sprites) { pbUpdate }
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
  end
end