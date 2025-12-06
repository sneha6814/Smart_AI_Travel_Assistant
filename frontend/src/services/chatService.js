import axios from "axios";

const API_URL = "http://localhost:8001"; // your FastAPI backend port

export default {
  async sendMessage(message) {
    try {
      const response = await axios.get(`${API_URL}/chatbot`, {
        params: { message: message }
      });
      return response.data; // { reply: "..." }
    } catch (error) {
      console.error("Error calling chatbot API:", error);
      throw error;
    }
  }
};
