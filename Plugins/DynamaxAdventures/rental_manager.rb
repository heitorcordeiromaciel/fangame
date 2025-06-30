module DynamaxAdventure
  class RentalSelectionScene
    ICON_PATH = "Graphics/Pokemon/Icons/" # Adjust if using custom path
    BG_PATH = "Graphics/Plugins/DynamaxAdventures/rental.png"
    SELECTOR_PATH = "Graphics/Plugins/DynamaxAdventures/rentalselector.png"
    NUM_OPTIONS = 4
    TOTAL_SELECTIONS = 3

    def initialize(viewport = nil)
      @viewport = viewport || Viewport.new(0, 0, 512, 384)
      @viewport.z = 999
      @sprites = {}
      @selected_pokemon = []
      @available_pool = RENTAL_POOL.dup.shuffle
      @rental_options = []
    end

    def main
      # Initialize the first set of 4 options
      refill_options

      setup_graphics
      selection_loop

      # Fade out before transition to MapScene
      @viewport.color = Color.new(0, 0, 0, 0)
      64.times do
        @viewport.color.alpha += 4
        Graphics.update
      end
      @viewport.color.alpha = 255

      dispose
      return @selected_pokemon
    end

    private

    def refill_options
      # Fill options until we have NUM_OPTIONS available, drawing from the available_pool
      while @rental_options.size < NUM_OPTIONS && !@available_pool.empty?
        @rental_options << @available_pool.pop
      end
    end

    def setup_graphics
      @sprites["bg"] = Sprite.new(@viewport)
      @sprites["bg"].bitmap = Bitmap.new(BG_PATH)

      @sprites["selector"] = Sprite.new(@viewport)
      @sprites["selector"].bitmap = Bitmap.new(SELECTOR_PATH)
      @sprites["selector"].x = 236 - 10 # slightly left of the rental icons (256 - 20)
      @sprites["selector"].y = 64

      @sprites["icons"] = []
      @rental_options.each_with_index do |data, i|
          pkmn = Pokemon.new(data[:species], 65)
          pkmn.form = data[:form] || 0

          icon = PokemonIconSprite.new(pkmn, @viewport)
          icon.x = 256
          icon.y = 64 + (i * 64)
          icon.z = 1
          @sprites["icons"] << icon
      end
      @sprites["confirm_label"] = Sprite.new(@viewport)
      @sprites["confirm_label"].bitmap = Bitmap.new(200, 32)  # Adjust size if needed

      # Set font style
      font = @sprites["confirm_label"].bitmap.font
      font.name = MessageConfig.pbTryFonts(["Power Green", "Power Red and Blue", "Verdana", "Arial"])
      font.size = 24
      font.color = Color.new(0, 0, 0)  # Black

      # Position bottom-left with padding
      @sprites["confirm_label"].x = 19
      @sprites["confirm_label"].y = 338

      # Draw text
      @sprites["confirm_label"].bitmap.draw_text(0, 0, 200, 32, "C: Confirm", 0)

      @sprites["selected_slots"] = []
      # Fade in
      @viewport.color = Color.new(0, 0, 0, 255)
      64.times do
        @viewport.color.alpha -= 4
        Graphics.update
      end
      @viewport.color.alpha = 0

    end

    def create_icons
      # Dispose old icons if they exist
      if @sprites["icons"]
        @sprites["icons"].each { |icon| icon.dispose if icon }
      end

      @sprites["icons"] = []
      @rental_options.each_with_index do |data, i|
        pkmn = Pokemon.new(data[:species], 65)
        pkmn.form = data[:form] || 0

        icon = PokemonIconSprite.new(pkmn, @viewport)
        icon.x = 100 # Adjust later
        icon.y = 50 + i * 70
        icon.z = 1
        @sprites["icons"] << icon
      end
    end

    def selection_loop
    index = 0
    loop do
        Graphics.update
        Input.update

        # If selection is complete, wait for player to confirm starting the adventure
        if @selected_pokemon.size >= TOTAL_SELECTIONS
        @sprites["selector"].visible = false

        if Input.trigger?(Input::C)
            if pbConfirmMessage("Start Dynamax Adventures?")
            break  # exit the loop and return the selected Pokémon
            else
            pbMessage("Take your time.")
            end
        end
        next
        end

        @sprites["selector"].visible = true
        @sprites["selector"].y = 80 + index * 64

        if Input.trigger?(Input::UP)
        index = (index - 1) % @rental_options.size
        pbPlayCursorSE
        elsif Input.trigger?(Input::DOWN)
        index = (index + 1) % @rental_options.size
        pbPlayCursorSE
        elsif Input.trigger?(Input::C)
        pbPlayDecisionSE
        if pbConfirmMessage("Choose this Pokémon?")
            add_to_selection(index)
        end
        end
    end
    end

    def add_to_selection(index)
    # Save selected data
    data = @rental_options[index]
    @selected_pokemon << data

    # Replace chosen Pokémon with new one from the pool, if available
    if !@available_pool.empty?
        @rental_options[index] = @available_pool.pop
    else
        @rental_options.delete_at(index)
    end

    # Refresh visible icons to reflect new choices
    refresh_rental_icons

    # Add selected icon to the left
    pkmn = Pokemon.new(data[:species], 65)
    pkmn.form = data[:form] || 0
    icon = PokemonIconSprite.new(pkmn, @viewport)
    icon.x = 64
    icon.y = 64 + ((@selected_pokemon.size - 1) * 64) + 5
    icon.z = 2
    @sprites["selected_slots"] << icon
    end

    def refresh_rental_icons
        @sprites["icons"].each { |icon| icon.dispose }
        @sprites["icons"] = []

        @rental_options.each_with_index do |data, i|
            pkmn = Pokemon.new(data[:species], 65)
            pkmn.form = data[:form] || 0

            icon = PokemonIconSprite.new(pkmn, @viewport)
            icon.x = 256
            icon.y = 64 + i * 64
            icon.z = 1
            @sprites["icons"] << icon
        end
    end


    def dispose
      @sprites.each_value do |val|
        if val.is_a?(Array)
          val.each { |s| s.dispose if s }
        else
          val.dispose if val
        end
      end
      @viewport.dispose
    end
  end
end
