#-------------------------------------------------------------------------------
# GameData class for regional dex species lists
#-------------------------------------------------------------------------------
module GameData
  class RegionalDex

    DATA          = {}
    DATA_FILENAME = "Data/pkmnhunt_regionaldex.dat"
    PBS_FILENAME  = "PBS/regional_dexes.txt"

    # Returns the array of species Symbols for the given regional dex index,
    # or an empty array if that index has not been compiled yet.
    def self.get(index)
      return DATA[index] || []
    end

    # Loads compiled data from the .dat cache into DATA.
    # Called by GameData.load_all at startup.
    def self.load
      return unless File.exist?(DATA_FILENAME)
      begin
        loaded = load_data(DATA_FILENAME)
        if loaded.is_a?(Hash)
          DATA.clear
          loaded.each { |k, v| DATA[k] = v }
        end
      rescue
        # Corrupted or missing .dat — will be rebuilt on next compile.
      end
    end

  end
end

#-------------------------------------------------------------------------------
# Hook GameData.load_all to also load our compiled cache
#-------------------------------------------------------------------------------
module GameData
  class << self
    unless respond_to?(:__pkmnhunt_rdex__load_all)
      alias __pkmnhunt_rdex__load_all load_all
    end

    def load_all
      __pkmnhunt_rdex__load_all
      GameData::RegionalDex.load
    end
  end
end

#-------------------------------------------------------------------------------
# Compiler — reads PBS/regional_dexes.txt and writes the .dat cache
#-------------------------------------------------------------------------------
module Compiler
  class << self
    unless respond_to?(:__pkmnhunt_rdex__compile_pbs_files)
      alias __pkmnhunt_rdex__compile_pbs_files compile_pbs_files
    end

    def compile_pbs_files(*args)
      __pkmnhunt_rdex__compile_pbs_files(*args)
      pkmnhunt_compile_regional_dexes
    end

    def pkmnhunt_compile_regional_dexes
      filename = GameData::RegionalDex::PBS_FILENAME

      unless File.exist?(filename)
        PkmnHunt.debug_log("#{filename} not found — skipping regional dex compilation.")
        return
      end

      data          = {}
      current_index = nil

      File.foreach(filename) do |raw|
        line = raw.chomp.strip
        # Strip UTF-8 BOM if present
        line = line[3..-1] if line[0, 3] == "\xEF\xBB\xBF"
        next if line.empty? || line[0, 1] == "#"

        if line[0, 1] == "["
          # Section header: [0], [1], etc.
          current_index = line[1, line.length - 2].strip.to_i
          data[current_index] ||= []
          next
        end

        next unless current_index

        # Each data line is one or more comma-separated species symbols.
        line.split(",").each do |part|
          sym_str = part.strip
          next if sym_str.empty?
          data[current_index] << sym_str.to_sym
        end
      end

      save_data(data, GameData::RegionalDex::DATA_FILENAME)

      GameData::RegionalDex::DATA.clear
      data.each { |k, v| GameData::RegionalDex::DATA[k] = v }

      PkmnHunt.debug_log("Compiled #{data.keys.length} regional dex section(s) from #{filename}.")
    end

  end
end
