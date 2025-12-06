<template>
  <div>
    <AdminHotels
      :hotels="hotels"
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
              :step=" key === 'rating' ? '0.1' : key === 'latitude' || key === 'longitude' ? '0.0000001' : '1' "
              required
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
import AdminHotels from "../components/Admin/AdminHotels.vue";
import { getHotels, createHotel, updateHotel, deleteHotel } from "../api/api";
import { getDestinations } from "../api/api";

export default {
  components: { AdminHotels },
  data() {
    return {
      hotels: [],
      destinations: [],
      showModal: false,
      modalTitle: "",
      modalData: {},
    };
  },
  async created() {
    this.hotels = (await getHotels()).data;
    this.destinations = (await getDestinations()).data;
  },
  methods: {
    isNumberField(key) {
      return ["price_per_night", "rating", "latitude", "longitude", "destination_id"].includes(key);
    },
    openModal(item = null) {
      this.modalTitle = item ? "Edit Hotel" : "Add Hotel";
      this.modalData = item
        ? { ...item }
        : { name: "", destination_id: this.destinations[0]?.id || 0, price_per_night: 0, address: "", rating: 0, amenities: "", latitude: 0, longitude: 0 };
      this.showModal = true;
    },
    async deleteItem(id) {
      if (confirm("Are you sure?")) {
        await deleteHotel(id);
        this.hotels = (await getHotels()).data;
      }
    },
    async saveModal() {
      if (this.modalData.id) await updateHotel(this.modalData.id, this.modalData);
      else await createHotel(this.modalData);
      this.closeModal();
      this.hotels = (await getHotels()).data;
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
