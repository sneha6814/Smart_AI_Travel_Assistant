<template>
  <div class="chat-window" ref="chatWindow">
    <div v-for="(msg, index) in messages" :key="index">
      <div v-if="msg.sender === 'user'" class="message user-message">
        {{ msg.text }}
      </div>
      <div v-else class="message bot-message">
        {{ msg.text }}
      </div>
    </div>

    <div v-if="isTyping" class="typing">
      AI Assistant is typing...
    </div>
  </div>
</template>

<script>
export default {
  name: "ChatWindow",
  props: ["messages", "isTyping"],
  mounted() {
    this.scrollToBottom();
  },
  watch: {
    messages() {
      this.scrollToBottom();
    },
  },
  methods: {
    scrollToBottom() {
      this.$nextTick(() => {
        const chat = this.$refs.chatWindow;
        chat.scrollTop = chat.scrollHeight;
      });
    },
  },
};
</script>

<style scoped>
.chat-window {
  height: 420px;
  overflow-y: auto;
  padding: 15px;
  background: #fff;
  border-radius: 10px;
  margin-bottom: 15px;
}

.message {
  max-width: 80%;
  padding: 10px 14px;
  margin: 8px 0;
  border-radius: 12px;
}

.user-message {
  background: #3b82f6;
  color: white;
  margin-left: auto;
}

.bot-message {
  background: #e5e7eb;
  color: #111;
  margin-right: auto;
}

.typing {
  font-size: 14px;
  color: #888;
  margin: 6px 0;
}
</style>
