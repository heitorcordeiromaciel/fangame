class AdventureHarvestScene
  def initialize(items)
    @items = items
    @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
    @viewport.z = 99999
    @sprites = {}
  end

  def pbStart
    pbFadeInAndShow(@sprites) do
      drawWindow
      waitForInput
    end
    pbFadeOutAndHide(@sprites)
    dispose
  end

  def drawWindow
    @sprites["bg"] = IconSprite.new(0, 0, @viewport)
    @sprites["bg"].setBitmap("Graphics/Pictures/Pokeventures/harvest_bg") if pbResolveBitmap("Graphics/Pictures/Pokeventures/harvest_bg")

    overlay = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
    @sprites["overlay"] = overlay
    base = Color.new(255, 255, 255)
    shadow = Color.new(80, 80, 80)
    pbSetSystemFont(overlay.bitmap)

    text = [["Items Collected", Graphics.width / 2, 20, 2, base, shadow]]
    y = 80
    @items.each do |item, count|
      name = GameData::Item.get(item).name
      text.push(["x#{count} #{name}", 60, y, 0, base, shadow])
      y += 32
    end
    pbDrawTextPositions(overlay.bitmap, text)
  end

  def waitForInput
    pbMessage(_INTL("Press Confirm to collect all items."))
    @items.each do |item, count|
      Kernel.pbReceiveItem(item, count)
    end
  end

  def dispose
    pbDisposeSpriteHash(@sprites)
    @viewport.dispose
  end
end
