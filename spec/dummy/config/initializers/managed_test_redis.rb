if Rails.env.test? && ENV.key?("DB_CACHE_HOST")
  require "action_cable/subscription_adapter/redis"

  # Action Cable subscribes to this control channel before applying channel_prefix.
  class ManagedCableRedis < Redis
    def subscribe(*channels, &)
      channels = ["#{ENV.fetch('DB_CACHE_DATABASE_PREFIX')}_action_cable_internal"] if channels == ["_action_cable_internal"]
      super
    end
  end

  ActionCable::SubscriptionAdapter::Redis.redis_connector = lambda do |config|
    ManagedCableRedis.new(
      **config.except(:adapter, :channel_prefix, :url),
      host: ENV.fetch("DB_CACHE_HOST"), port: Integer(ENV.fetch("DB_CACHE_PORT")),
      username: ENV.fetch("DB_CACHE_USERNAME"), password: ENV.fetch("DB_CACHE_PASSWORD"),
      db: Integer(ENV.fetch("DB_CACHE_DATABASE"))
    )
  end
end
