# config/initializers/sidekiq.rb
require "sidekiq"
require "sidekiq-cron"

redis_url = ENV.fetch("REDIS_URL") { "redis://localhost:6379/1" }

Sidekiq.configure_server do |config|
  config.redis = { url: redis_url }

  config.on(:startup) do
    Sidekiq::Cron::Job.create(
      name: "Sends reminder emails for books due today or in 3 days",
      cron: "0 8 * * *",
      class: "DueDateRemindersJob"
    )
  end

  Rails.logger.info "[Sidekiq] Server connected to Redis #{redis_url}"
end

Sidekiq.configure_client do |config|
  config.redis = { url: redis_url }
end