<template>
  <div>
    <AdminRestaurants
      :restaurants="restaurants"
      :destinations="destinations"
      @add="openModal()"
      @edit="openModal"
      @delete="deleteItem"
    />
    <div v-if="showModal" class="modal">
      <div class="modal-content">
        <h3>{{ modalTitle }}</h3>
        <form @submit.prevent="saveModal">
          <div v-for="(value, key) in modalData" :key="key">
            <label :for="key">{{ key.replace(/_/g, " ") }}</label>
            <input
              v-model.number="modalData[key]"
              :id="key"
              :type="isNumberField(key) ? 'number' : 'text'"
              :step=" key === 'rating' ? '0.1' : key === 'latitude' || key === 'longitude' ? '0.0000001' : '1' "              required
            />
          </div>
          <button type="submit">Save</button>
          <button type="button" @click="closeModal">Cancel</button>
        </form>
      </div>
    </div>
  </div>
</template>

<script>
import AdminRestaurants from "../components/Admin/AdminRestaurants.vue";
import { getRestaurants, createRestaurant, updateRestaurant, deleteRestaurant } from "../api/api";
import { getDestinations } from "../api/api";

export default {
  components: { AdminRestaurants },
  data() {
    return {
      restaurants: [],
      destinations: [],
      showModal: false,
      modalTitle: "",
      modalData: {},
    };
  },
  async created() {
    this.restaurants = (await getRestaurants()).data;
    this.destinations = (await getDestinations()).data;
  },
  methods: {
    isNumberField(key) {
      return ["average_cost", "rating", "latitude", "longitude", "destination_id"].includes(key);
    },
    openModal(item = null) {
      this.modalTitle = item ? "Edit Restaurant" : "Add Restaurant";
      this.modalData = item
        ? { ...item }
        : { name: "", destination_id: this.destinations[0]?.id || 0, cuisine_type: "", average_cost: 0, address: "", rating: 0, latitude: 0, longitude: 0 };
      this.showModal = true;
    },
    async deleteItem(id) {
      if (confirm("Are you sure?")) {
        await deleteRestaurant(id);
        this.restaurants = (await getRestaurants()).data;
      }
    },
    async saveModal() {
      if (this.modalData.id) await updateRestaurant(this.modalData.id, this.modalData);
      else await createRestaurant(this.modalData);
      this.closeModal();
      this.restaurants = (await getRestaurants()).data;
    },
    closeModal() {
      this.showModal = false;
      this.modalData = {};
    },
  },
};
</script>

<style scoped>
.modal { position: fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.4); display:flex; justify-content:center; align-items:center; }
.modal-content { background:#fff; padding:20px; border-radius:5px; width:400px; }
.modal-content form div { margin-bottom:10px; }
</style>
