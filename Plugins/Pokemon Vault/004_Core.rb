#===============================================================================
# Pokémon Vault – Core Storage System
#===============================================================================
# External, cross-save, cross-game Pokémon storage.
#===============================================================================

module PokemonVault
  VAULT_FOLDER_NAME = "PokemonVault"
  VAULT_FILE        = "vault.json"
  MAX_BOXES         = 400
  BOX_SIZE          = 30

  module_function

  #---------------------------------------------------------------------------
  # Vault Data
  #---------------------------------------------------------------------------

  def vault_directory
    parent = File.dirname(System.data_directory)
    dir = File.join(parent, VAULT_FOLDER_NAME)
    Dir.mkdir(dir) unless Dir.exist?(dir)
    return dir
  end

  def initialize_vault
    path = vault_path
    unless File.exist?(path)
      default_data = {
        "UUID" => "00000000-0000-0000-0000-000000000001",
        "Pokemon" => []
      }
      File.write(path, MiniJSON.save(default_data))
    end
  end

  def vault_path
    File.join(vault_directory, VAULT_FILE)
  end

  def empty_vault
    {
      "UUID" => "00000000-0000-0000-0000-000000000001",
      "Pokemon" => []
    }
  end

  def valid_vault?(vault)
    return false unless vault.is_a?(Hash)
    return false unless vault["Pokemon"].is_a?(Array)
    true
  end

  def load_vault
    return empty_vault unless File.exist?(vault_path)
    data = MiniJSON.parse(File.read(vault_path))
    valid_vault?(data) ? data : empty_vault
  rescue
    empty_vault
  end

  def save_vault(vault)
    File.open(vault_path, "w") do |f|
      f.write(MiniJSON.save(vault))
    end
  end

  #---------------------------------------------------------------------------
  # Eligibility Rules
  #---------------------------------------------------------------------------

  def storable_pokemon?(pkmn)
    return false if !pkmn
    return false if pkmn.egg?
    
    if pkmn.fused
      pbMessage(_INTL("Fused Pokémon cannot be transferred into the Vault. Please de-fuse them first."))
      return false
    end

    species = pkmn.species_data
    return false if species.has_flag?("NotTradeable")
    return false if species.has_flag?("NotStorable")

    true
  end

  #---------------------------------------------------------------------------
  # Vault Operations
  #---------------------------------------------------------------------------

  def first_empty_slot(vault)
    existing = vault["Pokemon"].map { |p| p["Slot"] }
    slot = 0
    loop do
      return slot unless existing.include?(slot)
      slot += 1
    end
  end

  def add_pokemon(pkmn)
    return false unless storable_pokemon?(pkmn)
    
    vault = load_vault
    return false unless vault && vault["Pokemon"]

    slot = first_empty_slot(vault) || 0  # compute slot however your system does
    pkmn_obj = PokemonHash.pokemon_to_hash(pkmn, slot)
    
    vault["Pokemon"] << pkmn_obj
    save_vault(vault)
    true
  end

  def remove_pokemon(slot)
    vault = load_vault
    return nil unless vault && vault["Pokemon"]

    # Find the Pokémon with the matching slot
    index = vault["Pokemon"].index { |p| p["Slot"] == slot }
    return nil unless index

    # Safety check for fusions already in the vault
    pkmn_hash = vault["Pokemon"][index]
    if pkmn_hash["PersistentData"] && pkmn_hash["PersistentData"]["fusion_pokemon"]
      pbMessage(_INTL("Fused Pokémon cannot be transferred out of the Vault. Please de-fuse them first."))
      return nil
    end

    pkmn_hash = vault["Pokemon"].delete_at(index)
    save_vault(vault)

    # Convert back to Pokémon object
    PokemonHash.hash_to_pokemon(pkmn_hash)
  end
  
  #---------------------------------------------------------------------------
  # Remove/Add From PC
  #---------------------------------------------------------------------------

  def remove_from_pc(box, slot)
    pkmn = $PokemonStorage[box, slot]
    return nil if !storable_pokemon?(pkmn)

    $PokemonStorage[box, slot] = nil
    pkmn
  end

  def add_to_pc(pkmn)
    return false if !pkmn
    return !$PokemonStorage.pbStoreCaught(pkmn).nil?
  end

end
