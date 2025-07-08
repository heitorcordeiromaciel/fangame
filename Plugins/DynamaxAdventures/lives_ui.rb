module DynamaxAdventure
  class LivesUI
    HEART_SIZE = 32
    HEART_IMAGE_PATH = "Graphics/Plugins/DynamaxAdventures/live.png"

    def initialize(lives)
      width = lives * HEART_SIZE + 32  # Add some padding on the right
      @viewport = Viewport.new(0, 0, width, HEART_SIZE)
      @viewport.z = 999
      @sprites = []
      @lives = 0
      load_heart_bitmap
      refresh(lives)
    end

    def load_heart_bitmap
      @heart_bitmap = Bitmap.new(HEART_IMAGE_PATH)
    rescue
      # If the heart image fails to load, create a fallback red square
      @heart_bitmap = Bitmap.new(HEART_SIZE, HEART_SIZE)
      @heart_bitmap.fill_rect(0, 0, HEART_SIZE, HEART_SIZE, Color.new(255, 0, 0))
    end

    def refresh(lives)
      return if lives == @lives  # No change, avoid redundant updates

      # Dispose old sprites
      @sprites.each(&:dispose)
      @sprites.clear

      # Create new heart sprites, spaced 32px apart
      lives.times do |i|
        sprite = Sprite.new(@viewport)
        sprite.bitmap = @heart_bitmap
        sprite.x = i * HEART_SIZE
        sprite.y = 0
        sprite.z = 1000
        @sprites << sprite
      end

      @lives = lives
    end

    def dispose
      @sprites.each(&:dispose)
      @heart_bitmap&.dispose
      @viewport&.dispose
    end
  end
end
