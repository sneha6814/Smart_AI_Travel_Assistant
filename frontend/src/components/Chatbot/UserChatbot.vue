<template>
  <div>
    <h2>Chatbot</h2>
    <div v-for="msg in messages" :key="msg.id">{{ msg.user }}: {{ msg.text }}</div>
    <input v-model="input" @keyup.enter="send" placeholder="Ask something..." />
  </div>
</template>

<script>
export default {
  data() { return { input: "", messages: [] }; },
  methods: {
    async send() {
      this.messages.push({ id: Date.now(), user: "You", text: this.input });
      // Call FastAPI NLP endpoint
      // const res = await axios.post("http://localhost:8000/chat", { message: this.input });
      // this.messages.push({ id: Date.now(), user: "Bot", text: res.data.answer });
      this.input = "";
    }
  }
};
</script>
