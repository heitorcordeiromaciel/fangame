class Pokemon
    attr_accessor :features, :persistent_data, :cobblemon_uuid, :ot_type
  
  alias vault_initialize initialize  
  def initialize(*args)
    @features         = []
    @persistent_data  = {}
    @cobblemon_uuid = nil
    @ot_type = nil
    vault_initialize(*args)
  end

  def features
    return @features ||= []
  end

  def persistent_data
    return @persistent_data ||= {}
  end

  def cobblemon_uuid
    return @cobblemon_uuid ||= nil
  end

  def ot_type
    return @ot_type ||= nil
  end
end