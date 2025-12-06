import { createRouter, createWebHistory } from "vue-router";
import Login from "../views/UserLogin.vue";
import Signup from "../views/UserSignup.vue";
import AdminDashboard from "../views/AdminDashboard.vue";
import AdminDestinationsPage from "../views/AdminDestinationsPage.vue";
import AdminHotelsPage from "../views/AdminHotelsPage.vue";
import AdminRestaurantsPage from "../views/AdminRestaurantsPage.vue";
import AdminAttractionsPage from "../views/AdminAttractionsPage.vue";
import UserDashboard from "../views/UserDashboard.vue";
import Recommendations from "../views/UserRecommendations.vue";
import UserItinerary from "../views/UserItinerary.vue";
import UserProfile from "../components/User/UserProfile.vue";
import UserChatbot from "../views/UserChatbot.vue";

function getUser() {
  return JSON.parse(localStorage.getItem("user")); 
}

const routes = [
  { path: "/", name: "Login", component: Login },
  { path: "/signup", name: "Signup", component: Signup },

  // Admin routes
  { 
    path: "/admin", 
    name: "AdminDashboard", 
    component: AdminDashboard,
    meta: { requiresAuth: true, role: "admin" },
    children: [
      { path: "destinations", component: AdminDestinationsPage },
      { path: "hotels", component: AdminHotelsPage },
      { path: "restaurants", component: AdminRestaurantsPage },
      { path: "attractions", component: AdminAttractionsPage },
    ]
  },

  // User routes
  { path: "/user", name: "UserDashboard", component: UserDashboard, meta: { requiresAuth: true, role: "user" } },
  { path: "/recommendations", name: "UserRecommendations", component: Recommendations, meta: { requiresAuth: true, role: "user" } },
  { path: "/itinerary", name: "UserItinerary", component: UserItinerary, meta: { requiresAuth: true, role: "user" } },
  { path: "/profile", name: "UserProfile", component: UserProfile, meta: { requiresAuth: true, role: "user" } },
  { path: "/chat", name: "UserChatbot", component: UserChatbot, meta: { requiresAuth: true, role: "user" } },
];

const router = createRouter({
  history: createWebHistory(),
  routes
});

// Navigation guard
router.beforeEach((to, from, next) => {
  const user = getUser();

  // Not logged in
  if (to.meta.requiresAuth && !user) {
    return next({ name: "Login" });
  }

  // Check role
  if (to.meta.role && user?.role !== to.meta.role) {
    if (user?.role === "admin") {
      return next({ name: "AdminDashboard" });
    } else if (user?.role === "user") {
      return next({ name: "UserDashboard" });
    } else {
      return next({ name: "Login" });
    }
  }

  next();
});

export default router;
