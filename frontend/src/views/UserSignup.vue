<template>
  <div>
    <h2>Sign Up</h2>
    <form @submit.prevent="signupUser">
      <input v-model="name" type="text" placeholder="Name" required />
      <input v-model="email" type="email" placeholder="Email" required />
      <input v-model="password" type="password" placeholder="Password" required />
      <select v-model="role" required>
        <option value="">Select Role</option>
        <option value="admin">Admin</option>
        <option value="user">User</option>
      </select>
      <button type="submit">Sign Up</button>
    </form>
    <p>Already have an account? <router-link to="/">Login</router-link></p>
    <p v-if="error" style="color:red">{{ error }}</p>
  </div>
</template>

<script>
import axios from "axios";

export default {
  data() {
    return {
      name: "",
      email: "",
      password: "",
      role: "",
      error: null
    };
  },
  methods: {
    async signupUser() {
      try {
        await axios.post("http://localhost:3000/api/v1/signup", {
          user: {
            name: this.name,
            email: this.email,
            password: this.password,
            role: this.role
          }
        });

        this.$router.push("/"); // redirect to login
      } catch (err) {
        this.error = err.response?.data?.errors?.join(", ") || "Signup failed";
      }
    }
  }
};
</script>

<style scoped>
input, select {
  display: block;
  margin: 10px 0;
  padding: 8px;
  width: 250px;
}
button {
  padding: 8px 16px;
}
</style>
