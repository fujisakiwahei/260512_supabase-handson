<script setup lang="ts">
const supabase = useSupabase();

type Food = {
  id: number;
  name: string;
  taste: string;
  created_at: string;
};

const foods = ref<Food[]>([]);

async function fetchFoods() {
  const { data, error } = await supabase.from("foods").select("*");

  if (error) {
    console.error(error);
    return;
  }

  foods.value = data ?? [];
}

onMounted(() => {
  fetchFoods();
});
</script>

<template>
  <div>
    <h1>Foods</h1>
    <pre>{{ foods }}</pre>
    <a href="/insert">INSERT</a>
  </div>
</template>
