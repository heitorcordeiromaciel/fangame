class DyniteShopNPC
  # Prices for items in Dynite Ore
  ITEM_PRICES = {
    :POTION      => 5,
    :SUPERPOTION => 10,
    :HYPERPOTION => 20,
    :REVIVE      => 30,
  }

  # Pokémon for sale with their prices and properties
  POKEMON_FOR_SALE = [
    { species: :ARTICUNO_1, level: 70, shiny: false, price: 300 },
    { species: :ZAPDOS_1,   level: 70, shiny: false,  price: 300 },
    { species: :MOLTRES_1, level: 70, shiny: false, price: 300 },
    # Add more here as you like
  ]

  def initialize
    @items = ITEM_PRICES.keys
    @pokemon = POKEMON_FOR_SALE
  end

  def interact
    pbMessage("Welcome to the Dynite Shop! Spend your Dynite Ore here.")

    loop do
      main_choices = ["Buy Items", "Buy Pokémon", "Leave"]
      main_choice = pbMessage("What would you like to do?", main_choices, main_choices.size)
      break if main_choice == 2  # Leave

      case main_choice
      when 0 then buy_items
      when 1 then buy_pokemon
      end
    end

    pbMessage("Thanks for visiting the Dynite Shop!")
  end

  private

  def buy_items
    loop do
      choices = @items.map { |item| "#{GameData::Item.get(item).name} - #{ITEM_PRICES[item]} Ore" }
      choices << "Back"
      choice = pbMessage("Select an item to buy:", choices, choices.size)
      break if choice == choices.size - 1

      item = @items[choice]
      price = ITEM_PRICES[item]

      if $bag.has?(:DYNITEORE, price)
        if pbConfirmMessage("Buy 1 #{GameData::Item.get(item).name} for #{price} Dynite Ore?")
          $bag.remove(:DYNITEORE, price)
          $bag.add(item, 1)
          pbMessage("You bought a #{GameData::Item.get(item).name}!")
        end
      else
        pbMessage("You don't have enough Dynite Ore.")
      end
    end
  end

  def buy_pokemon
    loop do
      choices = @pokemon.map.with_index do |pkmn_data, i|
        name = GameData::Species.get(pkmn_data[:species]).name
        "#{name} Lv#{pkmn_data[:level]} - #{pkmn_data[:price]} Ore"
      end
      choices << "Back"
      choice = pbMessage("Select a Pokémon to buy:", choices, choices.size)
      break if choice == choices.size - 1

      pkmn_data = @pokemon[choice]
      price = pkmn_data[:price]

      if $bag.has?(:DYNITEORE, price)
        if pbConfirmMessage("Buy #{GameData::Species.get(pkmn_data[:species]).name} for #{price} Dynite Ore?")
          $bag.remove(:DYNITEORE, price)
          pkmn = create_pokemon(pkmn_data)
          if $player.party_full?
            pbAddPokemonSilent(pkmn)
            pbMessage("Your party is full. The Pokémon was sent to your PC.")
          else
            $player.party.push(pkmn)
            pbMessage("You received a #{pkmn.name}!")
          end
        end
      else
        pbMessage("You don't have enough Dynite Ore.")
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
