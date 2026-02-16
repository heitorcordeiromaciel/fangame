MenuHandlers.add(:pause_menu, :achievements, {
  "name"  => _INTL("Achievements"),
  "order" => 22,
  "effect" => proc { |menu|
    pbPlayDecisionSE
    pbFadeOutIn do
      scene = PokemonMedalBox_Scene.new
      scene.pbStartScene
      scene.pbMain
      scene.pbEndScene
      menu.pbRefresh
    end
    next false
  }
})