module MiniJSON
  def self.parse(str)
    @i = 0
    @s = str.strip
    parse_value
  end

	def self.parse_value
		skip_ws
		case peek
		when '{' then parse_object
		when '[' then parse_array
		when '"' then parse_string
		when 't' then consume("true")  && true
		when 'f' then consume("false") && false
		when 'n' then consume("null")  && nil
		else parse_number
		end
	end

  def self.parse_object
    obj = {}
    consume('{')
    skip_ws
    until peek == '}'
      key = parse_string
      skip_ws
      consume(':')
      val = parse_value
      obj[key] = val
      skip_ws
      break if peek == '}'
      consume(',')
    end
    consume('}')
    obj
  end

  def self.parse_array
    arr = []
    consume('[')
    skip_ws
    until peek == ']'
      arr << parse_value
      skip_ws
      break if peek == ']'
      consume(',')
    end
    consume(']')
    arr
  end

  def self.parse_string
    consume('"')
    out = ""
    while (c = next_char) != '"'
      if c == '\\'
        c = next_char
        out << case c
        when 'n' then "\n"
        when 'r' then "\r"
        when 't' then "\t"
        when '"','\\' then c
        else c
        end
      else
        out << c
      end
    end
    out
  end

  def self.parse_number
    start = @i
    @i += 1 while @i < @s.size && @s[@i] =~ /[\d\.\-eE+]/
    num = @s[start...@i]
    num.include?('.') ? num.to_f : num.to_i
  end

	def self.consume(str)
		skip_ws
		str.each_char do |c|
			raise "Expected '#{c}'" unless next_char == c
		end
	end

  def self.next_char
    c = @s[@i]
    @i += 1
    c
  end

  def self.peek
    @s[@i]
  end

	def self.skip_ws
		@i += 1 while @s[@i] =~ /\s/ && @i < @s.size
	end

  def self.save(value)
    case value
    when Hash
        "{" + value.map { |k, v|
        "\"#{escape(k.to_s)}\":#{save(v)}"
        }.join(",") + "}"
    when Array
        "[" + value.map { |v| save(v) }.join(",") + "]"
    when String
        "\"#{escape(value)}\""
    when Symbol
        "\"#{escape(value.to_s)}\""
    when Numeric
        value.to_s
    when TrueClass
        "true"
    when FalseClass
        "false"
    when NilClass
        "null"
    else
        raise "Unsupported JSON type: #{value.class}"
    end
  end

  def self.escape(str)
    str.gsub(/["\\\n\r\t]/) do |c|
      case c
      when '"'  then '\"'
      when '\\' then '\\\\'
      when "\n" then '\n'
      when "\r" then '\r'
      when "\t" then '\t'
      end
    end
  end
end
