<script setup lang="ts">
const supabase = useSupabase();

type Food = {
  id: number;
  name: string;
  taste: string;
  created_at: string;
};

type InsertResult = {
  data: Food[] | null;
  status: number;
  statusText: string;
};

const insertResult = ref<InsertResult | null>(null);
const errorMessage = ref("");
const isSubmitting = ref(false);

const formattedData = computed(() => {
  if (!insertResult.value) {
    return "";
  }

  return JSON.stringify(insertResult.value.data, null, 2);
});

async function insertFood() {
  isSubmitting.value = true;
  errorMessage.value = "";
  insertResult.value = null;

  try {
    const response = await supabase
      .from("foods")
      .insert({
        name: "annin-dofu",
        taste: "甘い",
      })
      .select();

    if (response.error) {
      errorMessage.value = response.error.message;
      console.error(response.error);
      return;
    }

    insertResult.value = {
      data: response.data,
      status: response.status,
      statusText: response.statusText,
    };
  } finally {
    isSubmitting.value = false;
  }
}
</script>

<template>
  <div>
    <h1>Insert Food</h1>
    <button :disabled="isSubmitting" @click="insertFood">
      {{ isSubmitting ? "送信中..." : "Insert Food" }}
    </button>
    <h2>挿入する内容</h2>
    <p>name:annin-dofu</p>
    <p>taste:甘い</p>
    <a href="/">戻る</a>

    <p v-if="errorMessage">エラー: {{ errorMessage }}</p>

    <section v-if="insertResult">
      <h2>送信結果</h2>
      <p>ステータス: {{ insertResult.status }} {{ insertResult.statusText }}</p>
      <pre>{{ formattedData }}</pre>
    </section>
  </div>
</template>
