<template>
  <div id="app">
    <!-- Header -->
    <header v-if="showHeader">
      <h1>Smart AI Travel Assistant</h1>

      <!-- Navigation -->
      <nav v-if="isLoggedIn">
        <!-- Admin -->
        <router-link v-if="userRole==='admin'" to="/admin">Admin Dashboard</router-link>

        <!-- User -->
        <template v-if="userRole==='user'">
          <router-link to="/user">Home</router-link> |
          <router-link to="/recommendations">Recommendations</router-link> |
          <router-link to="/itinerary">Itinerary</router-link> |
          <router-link to="/profile">Profile</router-link> |
          <button @click="logout">Logout</button>
        </template>
      </nav>

      <!-- Guest -->
      <nav v-else>
        <router-link to="/">Login</router-link> |
        <router-link to="/signup">Sign Up</router-link>
      </nav>

      <hr />
    </header>

    <!-- Main Content -->
    <router-view @login-success="handleLoginSuccess"></router-view>

    <!-- Floating Chatbot Button -->
    <button
      v-if="isLoggedIn"
      @click="toggleChat"
      class="chat-toggle"
    >
      💬 Chat
    </button>

    <!-- Chatbot Widget -->
    <div v-if="showChat && isLoggedIn" class="chat-widget">
      <UserChatbot />
    </div>

    <!-- Footer -->
    <footer v-if="showHeader">
      © 2025 Smart AI Travel Assistant. All rights reserved.
    </footer>
  </div>
</template>

<script>
import UserChatbot from "./views/UserChatbot.vue";

export default {
  components: { UserChatbot },
  data() {
    return {
      isLoggedIn: false,
      userRole: null,
      showChat: false
    };
  },
  created() {
    // Initialize login state from localStorage
    const user = JSON.parse(localStorage.getItem("user"));
    if (user) {
      this.isLoggedIn = true;
      this.userRole = user.role;
    }
  },
  computed: {
    showHeader() {
      // Hide header on login and signup pages
      return this.$route.path !== "/" && this.$route.path !== "/signup";
    }
  },
  methods: {
    logout() {
      localStorage.removeItem("user");
      this.isLoggedIn = false;
      this.userRole = null;
      this.showChat = false;
      this.$router.push("/");
    },
    handleLoginSuccess(user) {
      this.isLoggedIn = true;
      this.userRole = user.role;
    },
    toggleChat() {
      this.showChat = !this.showChat;
    }
  }
};
</script>

<style>
#app {
  font-family: Arial, sans-serif;
  margin: 0 auto;
  max-width: 1000px;
  padding: 20px;
}

header, footer {
  text-align: center;
}

nav button {
  cursor: pointer;
  margin-left: 5px;
  padding: 5px 10px;
}

nav a {
  margin-right: 10px;
  text-decoration: none;
  color: #333;
}

nav a.router-link-active {
  font-weight: bold;
  color: #42b883;
}

/* Floating Chatbot Button */
.chat-toggle {
  position: fixed;
  bottom: 20px;
  right: 20px;
  background: #4f46e5;
  color: white;
  border: none;
  padding: 12px 18px;
  border-radius: 50px;
  cursor: pointer;
  z-index: 1000;
}

/* Floating Chatbot Widget */
.chat-widget {
  position: fixed;
  bottom: 70px;
  right: 20px;
  width: 360px;
  height: 500px;
  background: white;
  border-radius: 10px;
  box-shadow: 0 4px 16px rgba(0,0,0,0.2);
  z-index: 1000;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}
</style>
