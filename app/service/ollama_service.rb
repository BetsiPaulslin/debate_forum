# app/services/ollama_service.rb

require "net/http"
require "json"

class OllamaService
  class << self
    def config
      Rails.application.config.ollama
    end

    def ollama_url
      config.url
    end

    def model
      config.model
    end

    def timeout
      config.timeout
    end

    def chat(prompt)
      start_time = Time.current
      log_request("START", prompt: prompt)

      unless running?
        log_error("Ollama is not running at #{ollama_url}")
        return { error: "Ollama not running", duration: 0 }
      end

      uri = URI("#{ollama_url}/api/chat")
      http = Net::HTTP.new(uri.host, uri.port)
      http.read_timeout = timeout

      request = Net::HTTP::Post.new(uri)
      request["Content-Type"] = "application/json"

      request.body = {
        model: model,
        messages: [ { role: "user", content: prompt } ],
        stream: false
      }.to_json

      response = http.request(request)
      elapsed = Time.current - start_time

      if response.is_a?(Net::HTTPSuccess)
        result = JSON.parse(response.body)
        log_success("Response in #{elapsed.round(2)}s", result)
        result.merge("duration" => elapsed.round(2))
      else
        log_error("HTTP #{response.code}: #{response.body}")
        { error: response.body, status: response.code, duration: elapsed.round(2) }
      end
    rescue Net::ReadTimeout
      log_error("Request timed out after #{timeout}s")
      { error: "Request timed out", duration: Time.current - start_time }
    rescue => e
      log_error(e.message)
      { error: e.message, duration: Time.current - start_time }
    end

    def running?
      uri = URI("#{ollama_url}/api/tags")
      http = Net::HTTP.new(uri.host, uri.port)
      http.open_timeout = 2
      http.read_timeout = 2

      begin
        response = http.request(Net::HTTP::Get.new(uri))
        response.is_a?(Net::HTTPSuccess)
      rescue Errno::ECONNREFUSED, Errno::EHOSTUNREACH, Timeout::Error
        false
      end
    end

    private

    def log_request(type, data)
      log_entry = {
        timestamp: Time.current.iso8601,
        type: type,
        **data
      }
      write_log(log_entry)
    end

    def log_success(message, data)
      log_entry = {
        timestamp: Time.current.iso8601,
        type: "SUCCESS",
        message: message,
        data: data
      }
      write_log(log_entry)
    end

    def log_error(message)
      log_entry = {
        timestamp: Time.current.iso8601,
        type: "ERROR",
        message: message
      }
      write_log(log_entry)
    end

    def write_log(entry)
      log_file = Rails.root.join("log/ollama.log")
      File.open(log_file, "a") do |file|
        file.puts(entry.to_json)
      end
    rescue => e
      Rails.logger.error("Failed to write Ollama log: #{e.message}")
    end
  end
end
