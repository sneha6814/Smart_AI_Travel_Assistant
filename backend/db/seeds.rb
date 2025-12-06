destination_346 = Destination.find_or_create_by!(id: 346) do |d|
  d.name = "California"
  d.description = "Popular travel destination with national parks, beaches, and theme parks."
  d.average_budget = 1500
  d.best_season = "Spring and Fall"
  d.latitude = 36.7783
  d.longitude = -119.4179
  d.popularity_score = 90
end

# Hotels for destination 346
[
  { name: "Friesen and Sons Hotel", price_per_night: 120, rating: 4.2 },
  { name: "Grand Californian Hotel", price_per_night: 350, rating: 4.8 },
  { name: "Pacific Inn", price_per_night: 80, rating: 3.9 }
].each do |h|
  Hotel.find_or_create_by!(name: h[:name], destination: destination_346) do |hotel|
    hotel.latitude = destination_346.latitude + rand(-0.02..0.02)
    hotel.longitude = destination_346.longitude + rand(-0.02..0.02)
    hotel.price_per_night = h[:price_per_night]
    hotel.rating = h[:rating]
    hotel.address = Faker::Address.full_address
    hotel.amenities = "Free WiFi, Breakfast included, Pool"
    hotel.check_in_time = "14:00"
    hotel.check_out_time = "12:00"
  end
end

[
  { name: "Green Sushi", cuisine_type: "Japanese", average_cost: 25 },
  { name: "Orange Spoon", cuisine_type: "Italian", average_cost: 30 },
  { name: "Sunset Grill", cuisine_type: "American", average_cost: 20 }
].each do |r|
  Restaurant.find_or_create_by!(name: r[:name], destination: destination_346) do |rest|
    rest.latitude = destination_346.latitude + rand(-0.02..0.02)
    rest.longitude = destination_346.longitude + rand(-0.02..0.02)
    rest.cuisine_type = r[:cuisine_type]
    rest.average_cost = r[:average_cost]
    rest.rating = rand(3.5..5.0).round(1)
    rest.address = Faker::Address.full_address
    rest.opening_hours = "09:00 - 22:00"
  end
end
