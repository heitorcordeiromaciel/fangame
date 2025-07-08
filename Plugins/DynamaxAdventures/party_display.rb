module DynamaxAdventure
  class PartyDisplay
    def initialize(party)
      @party = party
      @viewport = Viewport.new(0, 0, 64, 384)
      @viewport.z = 1000
      @sprites = []
      @hp_bars = []
      create_sprites
    end

    def create_sprites
        dispose_sprites
        @party.each_with_index do |pkmn, i|
            y_pos = 60 + i * 80  # vertical position per party slot

            # Background behind icon + HP bar
            bg = Sprite.new(@viewport)
            bg.bitmap = Bitmap.new("Graphics/Plugins/DynamaxAdventures/partybg.png")
            bg.x = 0
            bg.y = y_pos - 4  # adjust if needed to vertically center the background
            bg.z = 999  # ensure it is under the icon and HP bar
            @sprites << bg

            # Icon
            icon = PokemonIconSprite.new(pkmn, @viewport)
            icon.y = y_pos
            icon.z = 1000
            @sprites << icon

            # HP bar
            bar = Sprite.new(@viewport)
            bar.bitmap = Bitmap.new(64, 8)
            bar.x = icon.x
            bar.y = icon.y + 64
            bar.z = 1000
            draw_hp_bar(bar.bitmap, pkmn.hp, pkmn.totalhp)
            @hp_bars << bar
        end
    end


    def draw_hp_bar(bmp, hp, total_hp)
      bmp.clear
      w = 64
      h = 8
      fill_width = [(hp * w / total_hp.to_f).floor, 0].max  

      back_color = Color.new(80, 80, 80)
      hp_color = (hp > total_hp / 2) ? Color.new(48, 192, 48) :
                  (hp > total_hp / 4) ? Color.new(248, 184, 0) :
                  Color.new(224, 0, 0)

      bmp.fill_rect(0, 0, w, h, back_color)
      bmp.fill_rect(0, 0, fill_width, h, hp_color)
    end

    def update_party(new_party)
      @party = new_party
      create_sprites
    end

    def refresh
      @party.each_with_index do |pkmn, i|
        draw_hp_bar(@hp_bars[i].bitmap, pkmn.hp, pkmn.totalhp)
      end
    end

    def dispose_sprites
      @sprites.each { |sprite| sprite.dispose if sprite }
      @hp_bars.each { |bar| bar.dispose if bar }
      @sprites.clear
      @hp_bars.clear
    end

    def dispose
      dispose_sprites
      @viewport.dispose
    end
  end
end
