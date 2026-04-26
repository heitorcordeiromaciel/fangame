module PkmnHunt
  # Thin accessors around the save global so no other file references it directly.
  # If the storage strategy ever changes, only this file needs updating.
  module SaveState

    def self.active_hunt
      $pkmnhunt_active_hunt
    end

    def self.active_hunt=(hunt_data)
      $pkmnhunt_active_hunt = hunt_data
    end

    def self.clear
      $pkmnhunt_active_hunt = nil
    end

    def self.hunt_active?
      !$pkmnhunt_active_hunt.nil?
    end

  end
end

# ---------------------------------------------------------------------------
# PE v21.1 SaveData registration — runs once at load time.
# ---------------------------------------------------------------------------
SaveData.register(:pkmnhunt) do
  save_value do
    # Serialize: convert HuntData → plain Hash before Marshal writes the save.
    # Storing the raw object would embed the class name in the binary file;
    # plain Hashes of Symbols survive class renames and field changes.
    hunt = PkmnHunt::SaveState.active_hunt
    hunt ? hunt.to_h : nil
  end

  load_value do |value|
    # Deserialize: reconstruct HuntData from the saved Hash (or nil).
    PkmnHunt::SaveState.active_hunt =
      value ? PkmnHunt::HuntData.from_h(value) : nil
  end

  new_game_value do
    # Fresh game — no hunt should carry over.
    PkmnHunt::SaveState.clear
  end
end
