class TrendingTagsService
  CACHE_KEY = "trending_tags"
  CACHE_EXPIRY = 1.hour

  def self.fetch(limit: 10)
    Rails.cache.fetch(CACHE_KEY, expires_in: CACHE_EXPIRY) do
      new(limit: limit).call
    end
  end

  def initialize(limit: 10)
    @limit = limit
  end

  def call
    Debate.pluck(:tags)
      .flatten
      .reject(&:blank?)
      .group_by(&:itself)
      .transform_values(&:count)
      .sort_by { |_, count| -count }
      .first(@limit)
  end
end
