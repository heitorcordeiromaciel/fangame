#-------------------------------------------------------------------------------
# GameData class for Medals / Achievements
#-------------------------------------------------------------------------------
module GameData
  class Medal
    attr_reader :id
    attr_reader :name
    attr_reader :icon
    attr_reader :rarity
    attr_reader :description
    attr_reader :tip
    attr_reader :tiplocked
    attr_reader :condition
    attr_reader :conditions
    attr_reader :conditionreq
    attr_reader :pbs_file_suffix

    DATA = {}
    DATA_FILENAME = "medals.dat"
    PBS_BASE_FILENAME = "medals"

    extend ClassMethodsSymbols
    include InstanceMethods

    #--------------------------------------------------------------------------
    # PBS schema
    #--------------------------------------------------------------------------
    SCHEMA = {
      "SectionName" => [:id,          "m"],
      "Name"        => [:name,        "s"],
      "Icon"        => [:icon,        "s"],
      "Rarity"      => [:rarity,       "s"],
      "Description" => [:description, "q"],
      "Tip"         => [:tip,         "q"],
      "Tiplocked"   => [:tiplocked,  "q"],
      #"Condition"   => [:condition,   "s?"],
      "Condition" => [:conditions, "*ss", nil, nil],
      "Conditionreq" => [:conditionreq, "s?"]
    }

    #--------------------------------------------------------------------------
    # Initialization
    #--------------------------------------------------------------------------
    def initialize(hash)
      @id           = hash[:id]
      @name         = hash[:name]        || "Unnamed Medal"
      @icon         = hash[:icon]        || "BASICMEDAL"
      @description  = hash[:description] || ""
      @tip          = hash[:tip]          || ""
      @tiplocked   = hash[:tiplocked]
      @pbs_file_suffix = hash[:pbs_file_suffix] || ""
      @rarity = hash[:rarity]&.to_s&.upcase&.to_sym

      #@condition = parse_condition(hash[:condition])
      #@conditions   = parse_conditions(hash[:condition])
      @conditions =
      (hash[:conditions] || []).map do |type, value|
    {   type: type.to_sym, value: value.to_sym }
      end
      #@conditionreq = parse_conditionreq(hash[:conditionreq])
      @conditionreq =
        case hash[:conditionreq]
        when String
          hash[:conditionreq].strip.upcase
        when Array
          hash[:conditionreq][0].to_s.strip.upcase
        else
          "ALL"
        end

      @conditionreq =
        case @conditionreq
        when "ANY" then :any
        else            :all
        end
    end

    #--------------------------------------------------------------------------
    # Condition parsing
    #--------------------------------------------------------------------------
    # Turns "Item,MEDALBOX" into:
    #   { :type => :Item, :value => :MEDALBOX }
=begin
    def parse_condition(value)
      return nil if value.nil?

      parts =
        case value
        when String
          value.split(",").map(&:strip)
        when Array
          value
        else
          return nil
        end

      return nil if parts.length < 2

      {
        :type  => parts[0].to_sym,
        :value => parts[1].to_sym
      }
    end
=end
    def parse_conditions(value)
      return [] if value.nil?

      parts =
        case value
        when String
          value.split(",").map(&:strip)
        when Array
          value
        else
          return []
        end

      return [] if parts.length < 2
      raise _INTL("Condition must be in pairs.") if parts.length.odd?

      conditions = []
      parts.each_slice(2) do |type, val|
        conditions << {
        :type  => type.to_sym,
        :value => val.to_sym
        }
      end

      return conditions
    end

    def parse_conditionreq(value)
      return :all if value.nil?

      case value.to_s.downcase
      when "any"
        :any
      when "all"
        :all
      else
        raise _INTL("Invalid Conditionreq: {1} , must be any or all", value)
      end
    end
    #--------------------------------------------------------------------------
    # Convenience helpers
    #--------------------------------------------------------------------------
    def has_condition?
      return !@condition.nil?
    end

    def condition_type
      return @condition ? @condition[:type] : nil
    end

    def condition_value
      return @condition ? @condition[:value] : nil
    end

    def has_conditions?
      !@conditions.empty?
    end

    def requires_all_conditions?
      @conditionreq == :all
    end

    def requires_any_condition?
      @conditionreq == :any
    end
  end
end

module GameData
  class << self
    alias __medals__load_all load_all unless method_defined?(:__medals__load_all)
  end

  def self.load_all
    __medals__load_all
    GameData::Medal.load
  end
end

#-------------------------------------------------------------------------------
# Compiler changes for Medals PBS
#-------------------------------------------------------------------------------
module Compiler
  module_function

  class << self
    alias __medals__compile_pbs_files compile_pbs_files unless method_defined?(:__medals__compile_pbs_files)
    alias __medals__write_all write_all unless method_defined?(:__medals__write_all)
  end

  #-----------------------------------------------------------------------------
  # Medal compilation functionality
  #-----------------------------------------------------------------------------
  def compile_medals(*paths)
    compile_PBS_file_generic(GameData::Medal, *paths) do |final_validate, hash|
      if final_validate
        validate_all_compiled_medals
      else
        validate_compiled_medal(hash)
      end
    end
  end

  #-----------------------------------------------------------------------------
  # Per-medal validation (called during compilation)
  #-----------------------------------------------------------------------------
=begin
  def validate_compiled_medal(hash)
    # Name must exist
    if !hash[:name] || hash[:name].empty?
      raise _INTL("Medal {1} is missing a Name.", hash[:id])
    end

    # Validate condition format if present
    if hash[:condition]
      parts =
        case hash[:condition]
        when String
          hash[:condition].split(",").map(&:strip)
        when Array
          hash[:condition]
        else
          nil
        end
      if !parts || parts.length < 2
        raise _INTL("Medal {1} has an invalid Condition format.", hash[:id])
      end
    end
  end
=end
  def validate_compiled_medal(hash)
    if !hash[:name] || hash[:name].empty?
      raise _INTL("Medal {1} is missing a Name.", hash[:id])
    end

    if hash[:condition]
      parts =
      case hash[:condition]
      when String
        hash[:condition].split(",").map(&:strip)
      when Array
        hash[:condition]
      else
        nil
      end

      if !parts || parts.length < 2 || parts.length.odd?
        raise _INTL(
          "Medal {1} has an invalid Condition format (must be pairs).",
          hash[:id]
        )
      end
    end

    if hash[:conditionreq]
      value =
        case hash[:conditionreq]
        when String
          hash[:conditionreq].strip.upcase
        when Array
          hash[:conditionreq][0].to_s.strip.upcase
        else
          ""
        end
      if value != "ANY" && value != "ALL"
        raise _INTL(
        "Medal {1} has invalid Conditionreq (Any or All).",
        hash[:id]
      )
      end
    end
  end

  #-----------------------------------------------------------------------------
  # Global validation (called after all medals compile)
  #-----------------------------------------------------------------------------
  def validate_all_compiled_medals
    # Reserved for cross-checks later (duplicates, story ordering, etc.)
  end

  #-----------------------------------------------------------------------------
  # Hook into PBS compilation
  #-----------------------------------------------------------------------------
  def compile_pbs_files(*args)
    __medals__compile_pbs_files(*args)
    compile_medals("PBS/medals.txt")
  end

  #-----------------------------------------------------------------------------
  # PBS writing functionality (optional but recommended)
  #-----------------------------------------------------------------------------
  def write_medals
    write_PBS_file_generic(GameData::Medal)
  end

  def write_all
    __medals__write_all
    write_medals
  end
end