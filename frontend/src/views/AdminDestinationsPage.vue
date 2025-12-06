<template>
  <div>
    <AdminDestinations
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
import AdminDestinations from "../components/Admin/AdminDestinations.vue";
import { getDestinations, createDestination, updateDestination, deleteDestination } from "../api/api";

export default {
  components: { AdminDestinations },
  data() {
    return {
      destinations: [],
      showModal: false,
      modalTitle: "",
      modalData: {},
      currentEntity: "destination",
    };
  },
  async created() {
    this.destinations = (await getDestinations()).data;
  },
  methods: {
    isNumberField(key) {
      return ["average_budget", "latitude", "longitude"].includes(key);
    },
    openModal(item = null) {
      this.modalTitle = item ? "Edit Destination" : "Add Destination";
      this.modalData = item
        ? { ...item }
        : { name: "", country: "", average_budget: 0, description: "", best_season: "", latitude: 0, longitude: 0 };
      this.showModal = true;
    },
    async deleteItem(id) {
      if (confirm("Are you sure?")) {
        await deleteDestination(id);
        this.destinations = (await getDestinations()).data;
      }
    },
    async saveModal() {
      if (this.modalData.id) await updateDestination(this.modalData.id, this.modalData);
      else await createDestination(this.modalData);
      this.closeModal();
      this.destinations = (await getDestinations()).data;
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
