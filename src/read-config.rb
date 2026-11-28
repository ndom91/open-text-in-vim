require "yaml"
require "json"

path = ARGV.fetch(0)

begin
  config = YAML.safe_load(File.read(path), permitted_classes: [], permitted_symbols: [], aliases: false)
  config = {} if config.nil?
  raise "expected a mapping of settings" unless config.is_a?(Hash)

  allowed = %w[session terminal herdr_path program]
  config.each do |key, value|
    raise "unknown setting #{key.inspect}" unless allowed.include?(key)
    unless value.is_a?(String) && !value.strip.empty? && !value.match?(/[\r\n\0]/)
      raise "#{key} must be a non-empty, single-line string"
    end
    raise "program must be a binary name, not a path" if key == "program" && value.include?("/")
  end

  puts JSON.generate(config)
rescue Psych::Exception, SystemCallError, RuntimeError => error
  warn "Invalid configuration in #{path}: #{error.message}"
  exit 1
end
