class AdventureHarvestScene
  GRID_START_X = 64
  GRID_START_Y = 128
  CELL_W = 64
  CELL_H = 64
  MAX_COLS = 6
  MAX_ROWS = 3
  MAX_SLOTS = MAX_COLS * MAX_ROWS

  def initialize(items)
    # Normalize items into an ordered array of hashes [{:item=>:POTION, :count=>2}, ...]
    @items = []
    if items.respond_to?(:each_pair) # Hash
      items.each_pair { |k,v| @items << {item: k, count: v} }
    elsif items.is_a?(Array) && items.all? { |e| e.is_a?(Array) && e.length >= 2 }
      items.each { |k,v| @items << {item: k, count: v} }
    else
      # Fallback: try enumerating two-value pairs
      items.each { |pair| @items << {item: pair[0], count: pair[1] } } rescue nil
    end

    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @sprites = {}
    @cursor = :confirm     # :confirm or integer index into @items (0..)
  end

  def pbStart
    drawWindow
    create_grid_sprites
    create_cursor_sprite
    pbFadeInAndShow(@sprites)

    input_loop

    collectItems
    pbFadeOutAndHide(@sprites)
    dispose
  end

  def drawWindow
    @sprites["bg"] = Sprite.new(@viewport)
    @sprites["bg"].bitmap = RPG::Cache.load_bitmap("Graphics/Pictures/Pokeventures/", "harvest_bg")

    @sprites["overlay"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    overlay = @sprites["overlay"].bitmap
    pbSetSystemFont(overlay)

    base   = Color.new(239,239,239)
    shadow = Color.new(140,140,140)

    # Header text
    header_text = [
      ["Items Collected", Graphics.width / 2, 25, 2, base, shadow],
      ["Confirm", Graphics.width / 2, Graphics.height - 40, 2, base, shadow]
    ]
    pbDrawTextPositions(overlay, header_text)
  end

  def create_grid_sprites
    # Clean old sprites first
    (0...MAX_SLOTS).each do |i|
      ["border_#{i}", "item_#{i}"].each do |key|
        if @sprites[key]
          @sprites[key].dispose
          @sprites.delete(key)
        end
      end
    end

    overlay = @sprites["overlay"].bitmap
    base   = Color.new(239,239,239)
    shadow = Color.new(140,140,140)

    @items_to_show = @items[0, MAX_SLOTS] || []

    @items_to_show.each_with_index do |entry, index|
      col = index % MAX_COLS
      row = index / MAX_COLS
      x = GRID_START_X + col * CELL_W
      y = GRID_START_Y + row * CELL_H

      # Border sprite
      border = Sprite.new(@viewport)
      border.bitmap = RPG::Cache.load_bitmap("Graphics/Pictures/Pokeventures/", "harvest_border")
      border.x = x
      border.y = y
      @sprites["border_#{index}"] = border

      # Item icon (48x48 centered)
      icon = Sprite.new(@viewport)
      begin
        icon.bitmap = Bitmap.new(GameData::Item.icon_filename(entry[:item]))
      rescue
        icon.bitmap = Bitmap.new(48, 48)
        icon.bitmap.fill_rect(0, 0, 48, 48, Color.new(200, 0, 0))
      end
      icon.x = x + (CELL_W - 48) / 2
      icon.y = y + (CELL_H - 48) / 2
      @sprites["item_#{index}"] = icon
    end

    # Confirm button hitbox (invisible)
    confirm_x = Graphics.width / 2 - CELL_W / 2
    confirm_y = Graphics.height - 72
    confirm = Sprite.new(@viewport)
    confirm.bitmap = RPG::Cache.load_bitmap("Graphics/Pictures/Pokeventures/", "harvest_border")
    confirm.x = confirm_x
    confirm.y = confirm_y
    confirm.visible = false
    @sprites["confirm"] = confirm
  end

  def create_cursor_sprite
    cursor = Sprite.new(@viewport)
    cursor.bitmap = RPG::Cache.load_bitmap("Graphics/Pictures/Pokeventures/", "cursor")
    cursor.z = 999999
    @sprites["cursor"] = cursor
    place_cursor_sprite
  end

  def place_cursor_sprite
    cur = @sprites["cursor"]
    return unless cur
    if @cursor == :confirm
      cx = Graphics.width / 2 - CELL_W / 2 + 40
      cy = Graphics.height - 96
      cur.x = cx
      cur.y = cy
    else
      idx = @cursor.to_i
      col = idx % MAX_COLS
      row = idx / MAX_COLS
      cx = GRID_START_X + col * CELL_W
      cy = GRID_START_Y + row * CELL_H
      cur.x = cx + 25
      cur.y = cy - 10
    end
  end

  def input_loop
    loop do
      Graphics.update
      Input.update
      pbUpdateSpriteHash(@sprites)
      # Confirm/Select on Confirm only collects and exits
      if @cursor == :confirm
        if Input.trigger?(Input::C) || (Input.const_defined?(:X) && Input.trigger?(Input::X))
          pbPlayCursorSE
          break
        end
      else
        # If on an item and press confirm -> delete option
        if Input.trigger?(Input::C) || (Input.const_defined?(:X) && Input.trigger?(Input::X))
          idx = @cursor.to_i
          entry = @items_to_show[idx]
          if entry
            if pbConfirmMessage(_INTL("Delete this item?"))
              delete_item_at_index(idx)
              # If no more items, move cursor to confirm
              @cursor = :confirm if @items_to_show.empty?
              place_cursor_sprite
            end
          end
        end
      end

      # Movement
      if Input.trigger?(Input::RIGHT)
        move_right
      elsif Input.trigger?(Input::LEFT)
        move_left
      elsif Input.trigger?(Input::DOWN)
        move_down
      elsif Input.trigger?(Input::UP)
        move_up
      elsif Input.trigger?(Input::BACK)
        # treat BACK as cancel -> jump to confirm (like starting state)
        @cursor = :confirm
        place_cursor_sprite
      end
    end
  end

  # Movement helpers
  def move_right
    if @cursor == :confirm
      # remain on confirm
      pbPlayBuzzerSE
      return
    end
    idx = @cursor.to_i
    col = idx % MAX_COLS
    new_idx = idx
    if col < (MAX_COLS - 1) && (idx + 1) < @items_to_show.length
      new_idx = idx + 1
    end
    if new_idx == idx
      pbPlayBuzzerSE
    else
      @cursor = new_idx
      pbPlayCursorSE
    end
    place_cursor_sprite
  end

  def move_left
    if @cursor == :confirm
      # move from confirm to last shown item (rightmost of last row if exists)
      if @items_to_show.any?
        @cursor = @items_to_show.length - 1
        pbPlayCursorSE
      else
        pbPlayBuzzerSE
      end
      place_cursor_sprite
      return
    end
    idx = @cursor.to_i
    col = idx % MAX_COLS
    if col > 0
      @cursor = idx - 1
      pbPlayCursorSE
    else
      pbPlayBuzzerSE
    end
    place_cursor_sprite
  end

  def move_down
    if @cursor == :confirm
      pbPlayBuzzerSE
      return
    end
    idx = @cursor.to_i
    row = idx / MAX_COLS
    if row < (MAX_ROWS - 1)
      target = idx + MAX_COLS
      if target < @items_to_show.length
        @cursor = target
        pbPlayCursorSE
      else
        # If there's no item below, go to confirm instead
        @cursor = :confirm
        pbPlayCursorSE
      end
    else
      # on last row -> go to confirm
      @cursor = :confirm
      pbPlayCursorSE
    end
    place_cursor_sprite
  end

  def move_up
    if @cursor == :confirm
      # go to last filled cell
      if @items_to_show.any?
        @cursor = @items_to_show.length - 1
        pbPlayCursorSE
      else
        pbPlayBuzzerSE
      end
      place_cursor_sprite
      return
    end
    idx = @cursor.to_i
    if idx >= MAX_COLS
      @cursor = idx - MAX_COLS
      pbPlayCursorSE
    else
      pbPlayBuzzerSE
    end
    place_cursor_sprite
  end

  # Delete an item from the real @items array and reflow sprites
  def delete_item_at_index(idx)
    # Convert show-index to global index (we show first MAX_SLOTS items)
    global_idx = idx
    # Remove from @items array
    @items.delete_at(global_idx)
    # Recreate shown items and their sprites
    create_grid_sprites
    # Ensure cursor remains within bounds
    if @items_to_show.length == 0
      @cursor = :confirm
    else
      @cursor = [global_idx, @items_to_show.length - 1].min
    end
    place_cursor_sprite
  end

  def collectItems
    # Add all remaining items to bag (original behavior)
    @items.each do |entry|
      item = entry[:item]
      count = entry[:count] || 1
      $bag.add(item, count) rescue $PokemonBag.pbStoreItem(item, count)
    end
  end

  def dispose
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
  end
end
