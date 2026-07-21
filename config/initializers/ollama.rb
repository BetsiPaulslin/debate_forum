Rails.application.configure do
  config.ollama = ActiveSupport::OrderedOptions.new
  config.ollama.url = ENV.fetch("OLLAMA_URL", "http://localhost:11434")
  config.ollama.model = ENV.fetch("OLLAMA_MODEL", "qwen2.5-coder:3b")
  config.ollama.timeout = ENV.fetch("OLLAMA_TIMEOUT", 120).to_i
end
