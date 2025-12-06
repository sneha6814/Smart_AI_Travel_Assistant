<template>
  <div class="chatbot-container">
    <!-- Chat header -->
    <div class="chat-header">
      🧭 Travel Assistant
    </div>

    <!-- Chat messages -->
    <div class="chat-messages">
      <div
        v-for="(msg, index) in messages"
        :key="index"
        :class="['chat-message', msg.sender]"
      >
        {{ msg.text }}
      </div>
      <div v-if="isTyping" class="chat-message bot">Typing...</div>
    </div>

    <!-- Input area -->
    <div class="chat-input">
      <input
        type="text"
        v-model="inputMessage"
        @keyup.enter="sendMessage"
        placeholder="Ask me about your trip..."
      />
      <button @click="sendMessage">Send</button>
    </div>
  </div>
</template>

<script>
import chatService from "../services/chatService.js";

export default {
  name: "UserChatbot",
  data() {
    return {
      messages: [
        { text: "Hello! I'm your travel assistant. Ask me about destinations, hotels, or itineraries.", sender: "bot" }
      ],
      inputMessage: "",
      isTyping: false
    };
  },
  methods: {
    async sendMessage() {
      const text = this.inputMessage.trim();
      if (!text) return;

      // Add user message
      this.messages.push({ text, sender: "user" });
      this.inputMessage = "";
      this.isTyping = true;

      try {
        // Call backend ML/FastAPI service
        const response = await chatService.sendMessage(text);
        this.messages.push({ text: response.text, sender: "bot" });
      } catch (err) {
        this.messages.push({ text: "⚠️ Unable to connect to AI service.", sender: "bot" });
      }

      this.isTyping = false;

      // Scroll to bottom
      this.$nextTick(() => {
        const container = this.$el.querySelector(".chat-messages");
        container.scrollTop = container.scrollHeight;
      });
    }
  }
};
</script>

<style scoped>
.chatbot-container {
  display: flex;
  flex-direction: column;
  height: 100%;
  font-family: Arial, sans-serif;
}

/* Header */
.chat-header {
  background-color: #4f46e5;
  color: white;
  padding: 10px;
  text-align: center;
  font-weight: bold;
}

/* Messages area */
.chat-messages {
  flex: 1;
  padding: 10px;
  overflow-y: auto;
  background: #f5f5f5;
}

/* Message styles */
.chat-message {
  padding: 8px 12px;
  margin-bottom: 8px;
  border-radius: 12px;
  max-width: 80%;
  word-wrap: break-word;
}

.chat-message.user {
  background-color: #42b883;
  color: white;
  align-self: flex-end;
}

.chat-message.bot {
  background-color: #e5e5e5;
  color: #333;
  align-self: flex-start;
}

/* Input area */
.chat-input {
  display: flex;
  border-top: 1px solid #ccc;
  padding: 8px;
  background: white;
}

.chat-input input {
  flex: 1;
  padding: 8px 12px;
  border: 1px solid #ccc;
  border-radius: 12px;
}

.chat-input button {
  margin-left: 8px;
  padding: 8px 12px;
  border: none;
  background-color: #4f46e5;
  color: white;
  border-radius: 12px;
  cursor: pointer;
}
</style>
