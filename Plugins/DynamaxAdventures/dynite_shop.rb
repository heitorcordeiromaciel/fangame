class DyniteShopNPC
  # Prices for items in Dynite Ore
  ITEM_PRICES = {
    :CHERISHBALL => 5,
    :ABILITYCAPSULE => 100,
    :BOTTLECAP => 150,
    :ABILITYPATCH => 200,
    :GOLDBOTTLECAP => 300,
    :EXPCANDYXL => 10
  }

  # Pokémon for exchange with their prices and properties
  POKEMON_FOR_SALE = [
    { species: :ARTICUNO_1, level: 70, shiny: false, price: 300 },
    { species: :ZAPDOS_1,   level: 70, shiny: false, price: 300 },
    { species: :MOLTRES_1,  level: 70, shiny: false, price: 300 },
    # Add more here as needed
  ]

  def initialize
    @items = ITEM_PRICES.keys
    @pokemon = POKEMON_FOR_SALE
  end

  def interact
    pbMessage("Ah, a fellow Dynite enthusiast! I trade rare treasures for Dynite Ore.")
    
    loop do
      main_choices = ["Trade for Items", "Trade for Pokémon", "Leave"]
      main_choice = pbMessage("What are you looking to exchange today?", main_choices, main_choices.size)
      break if main_choice == 2  # Leave

      case main_choice
      when 0 then trade_items
      when 1 then trade_pokemon
      end
    end

    pbMessage("Keep exploring! There's always more Dynite Ore out there!")
  end

  private

  def trade_items
    loop do
      choices = @items.map { |item| "#{GameData::Item.get(item).name} - #{ITEM_PRICES[item]} Ore" }
      choices << "Back"
      choice = pbMessage("These are the treasures I've gathered. Anything catch your eye?", choices, choices.size)
      break if choice == choices.size - 1

      item = @items[choice]
      price = ITEM_PRICES[item]

      if $bag.has?(:DYNITEORE, price)
        if pbConfirmMessage("Hand over #{price} Dynite Ore for a #{GameData::Item.get(item).name}?")
          $bag.remove(:DYNITEORE, price)
          $bag.add(item, 1)
          pbMessage("A fine trade! Here's your #{GameData::Item.get(item).name}.")
        end
      else
        pbMessage("Hmm... you're short on Dynite Ore for that one.")
      end
    end
  end

  def trade_pokemon
    loop do
      choices = @pokemon.map do |pkmn_data|
        name = GameData::Species.get(pkmn_data[:species]).name
        "#{name} Lv#{pkmn_data[:level]} - #{pkmn_data[:price]} Ore"
      end
      choices << "Back"
      choice = pbMessage("Some incredible partners I've come across... interested in one?", choices, choices.size)
      break if choice == choices.size - 1

      pkmn_data = @pokemon[choice]
      price = pkmn_data[:price]

      if $bag.has?(:DYNITEORE, price)
        if pbConfirmMessage("Exchange #{price} Dynite Ore for #{GameData::Species.get(pkmn_data[:species]).name}?")
          $bag.remove(:DYNITEORE, price)
          pkmn = create_pokemon(pkmn_data)
          if $player.party_full?
            pbAddPokemonSilent(pkmn)
            pbMessage("No space? No worries — it's waiting in your PC.")
          else
            $player.party.push(pkmn)
            pbMessage("Treat #{pkmn.name} well! It’s got quite the history.")
          end
        end
      else
        pbMessage("Afraid you don’t have enough Ore for that beauty.")
      end
    end
  end

  def create_pokemon(data)
    pkmn = Pokemon.new(data[:species], data[:level])
    pkmn.shiny = data[:shiny]
    pkmn.heal
    pkmn
  end
end
