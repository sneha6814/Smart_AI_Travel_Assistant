import axios from "axios";

const BASE_URL = "http://localhost:3000/api/v1";

export const api = axios.create({ baseURL: BASE_URL });

// Admin APIs
export const getDestinations = () => api.get("/destinations");
export const createDestination = (data) => api.post("/destinations", { destination: data });
export const updateDestination = (id, data) => api.put(`/destinations/${id}`, { destination: data });
export const deleteDestination = (id) => api.delete(`/destinations/${id}`);

export const getHotels = () => api.get("/hotels");
export const createHotel = (data) => api.post("/hotels", { hotel: data });
export const updateHotel = (id, data) => api.put(`/hotels/${id}`, { hotel: data });
export const deleteHotel = (id) => api.delete(`/hotels/${id}`);

export const getRestaurants = () => api.get("/restaurants");
export const createRestaurant = (data) => api.post("/restaurants", { restaurant: data });
export const updateRestaurant = (id, data) => api.put(`/restaurants/${id}`, { restaurant: data });
export const deleteRestaurant = (id) => api.delete(`/restaurants/${id}`);

export const getAttractions = () => api.get("/attractions");
export const createAttraction = (data) => api.post("/attractions", { attraction: data });
export const updateAttraction = (id, data) => api.put(`/attractions/${id}`, { attraction: data });
export const deleteAttraction = (id) => api.delete(`/attractions/${id}`);

// User APIs
export const searchDestinations = (params) => api.get("/search/destinations", { params });
export const searchHotels = (params) => api.get("/search/hotels", { params });
export const searchRestaurants = (params) => api.get("/search/restaurants", { params });
export const searchAttractions = (params) => api.get("/search/attractions", { params });


export const getItineraries = () => api.get("/itineraries");
export const createItinerary = (data) => api.post("/itineraries", { itinerary: data });
export const addItineraryItem = (itineraryId, data) =>
  api.post(`/itineraries/${itineraryId}/itinerary_items`, { itinerary_item: data });
export const getDashboard = (itineraryId) => api.get(`/itineraries/${itineraryId}/dashboard`);

export const getAllForUserDashboard = () => {
  return axios.get(`${BASE_URL}/user_dashboard`);
};

export const getRecommendations = async () => {
  return await axios.get(`${BASE_URL}/recommendations`);
};