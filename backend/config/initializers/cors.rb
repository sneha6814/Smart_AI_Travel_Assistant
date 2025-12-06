Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins '*'  # you can also use 'http://localhost:8080' for frontend only
    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head]
  end
end
