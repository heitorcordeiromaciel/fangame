class Pokemon
    attr_accessor :features, :persistent_data, :cobblemon_uuid
  
  alias vault_initialize initialize  
  def initialize(*args)
    @features         = []
    @persistent_data  = {}
    @cobblemon_uuid = nil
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
end