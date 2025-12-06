<template>
  <div>
    <AdminAttractions
      :attractions="attractions"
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
              :step="key==='ticket_price'?0.1:1"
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
import AdminAttractions from "../components/Admin/AdminAttractions.vue";
import { getAttractions, createAttraction, updateAttraction, deleteAttraction } from "../api/api";
import { getDestinations } from "../api/api";

export default {
  components: { AdminAttractions },
  data() {
    return {
      attractions: [],
      destinations: [],
      showModal: false,
      modalTitle: "",
      modalData: {},
    };
  },
  async created() {
    this.attractions = (await getAttractions()).data;
    this.destinations = (await getDestinations()).data;
  },
  methods: {
    isNumberField(key) {
      return ["ticket_price", "latitude", "longitude", "destination_id"].includes(key);
    },
    openModal(item = null) {
      this.modalTitle = item ? "Edit Attraction" : "Add Attraction";
      this.modalData = item
        ? { ...item }
        : { name: "", destination_id: this.destinations[0]?.id || 0, category: "", ticket_price: 0, opening_hours: "", description: "", latitude: 0, longitude: 0 };
      this.showModal = true;
    },
    async deleteItem(id) {
      if (confirm("Are you sure?")) {
        await deleteAttraction(id);
        this.attractions = (await getAttractions()).data;
      }
    },
    async saveModal() {
      if (this.modalData.id) await updateAttraction(this.modalData.id, this.modalData);
      else await createAttraction(this.modalData);
      this.closeModal();
      this.attractions = (await getAttractions()).data;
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
