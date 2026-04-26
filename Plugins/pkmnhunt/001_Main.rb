module PkmnHunt
  VERSION = "0.1".freeze

  # Set to true during development to print debug messages to the console.
  DEBUG = false

  def self.debug_log(msg)
    puts "[PkmnHunt] #{msg}" if DEBUG
  end
end
