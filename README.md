# 260512_supabase-handson

Supabaseの接続・DB操作・マイグレーションを実践するリポジトリです。

## コマンド参考

[Supabase CLI コマンドリストTips](https://zenn.dev/masa9436/articles/f62306911887ce)

## やること

- [x] supabaseのセットアップ
- [x] supabaseのリモートプロジェクトとローカルを紐付け
- [x] 新規マイグレーションをCLIで作成
- [ ] テーブルの作成や読み取りがCLIからできるようにする

## supabaseのセットアップ（[ref](https://supabase.com/docs/guides/local-development?queryGroups=package-manager&package-manager=pnpm)）

1. `npm install supabase --save-dev`で、プロジェクトにSupabaseをインストール
2. `npx supabase init`で初期化
3. Dockerを起動して、`pnpx supabase start`でローカルのSupabaseを立ち上げ

## supabaseのリモートプロジェクトとローカルを紐付け

1. `pnpx supabase login`でSupabaseにログイン
2. `pnpx supabase projects list`でプロジェクト一覧を表示
3. `pnpx supabase link --project-ref <your-project-ref>`でリンク（SupabaseでSettings/Generalから取得）

## 新規マイグレーションをCLIで作成（link前提）

1. `pnpx supabase migration list`で現状チェック
2. `pnpx supabase migration new {num_descriptive_name}`で新しいマイグレーションファイルをローカルに作成
3. `pnpx supabase migration up`で、ローカルのマイグレーションファイルをローカルのSupabaseに反映
4. `pnpx supabase db push`でローカルのマイグレーションファイルをリモートのSupabaseに反映

### memo

- ローカルのマイグレーションファイルは、未適用ならリネームしてOK
- マイグレーションファイルに書くのは純粋はPostgreSQL
- `public.foods`は、publicスキーマにfoodsテーブルを作るということ。[sql例](./supabase/migrations/20260512011419_001_create_table.sql)
- ローカルとリモート別々にマイグレーション適用するならローカル要らなくね？と思ったが、ローカルは確認用として重要らしい。一旦ローカルで壊れていないかを確かめる。
- linkは/supabase/にある設定ファイルに情報を書き込んでいる。ではDockerで立ち上げてるローカルSupabase不要では？と思ったが裏でなんやかんややっているので必要らしい。とりあえず立てておくか。
- ローカルは実データじゃなくて、スキーマの確認用として捉える。常に最新データを同期しておく必要はない。

## テーブルの作成や読み取りがCLIからできるようにする

### 1. Supabase Data API を有効化

Supabase Dashboard  
→ Project Settings  
→ Data API  
→ Enable

### 2. APIキー取得

Supabase Dashboard  
→ Project Settings  
→ API

取得するもの：

- Project URL
- Publishable key

### 3. ライブラリインストール

```bash
pnpm add @supabase/supabase-js
```

### 4. `.env` 作成

```env
NUXT_PUBLIC_SUPABASE_URL=https://xxxxx.supabase.co
NUXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxxxx
```

### 5. `nuxt.config.ts`

```ts
export default defineNuxtConfig({
  runtimeConfig: {
    public: {
      supabaseUrl: process.env.NUXT_PUBLIC_SUPABASE_URL,
      supabasePublishableKey: process.env.NUXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY,
    },
  },
});
```

### 6. Supabase Client 作成

`/composables/useSupabase.ts`

```ts
import { createClient } from "@supabase/supabase-js";

export const useSupabase = () => {
  const config = useRuntimeConfig();

  return createClient(config.public.supabaseUrl, config.public.supabasePublishableKey);
};
```

### 7. SELECT してみる

`app.vue`

```vue
<script setup lang="ts">
const supabase = useSupabase();
const foods = ref([]);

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
  </div>
</template>
```

### 8. INSERT してみる

```ts
async function insertFood() {
  const { data, error } = await supabase
    .from("foods")
    .insert({
      name: "カレー",
      taste: "辛い",
    })
    .select();

  if (error) {
    console.error(error);
    return;
  }

  console.log(data);
}
```
↓
```js
// 戻り値
{
  "data": [
    {
      "id": 3,
      "name": "Han"
    },
    {
      "id": 2,
      "name": "Leia"
    },
    {
      "id": 1,
      "name": "Luke"
    }
  ],
  "status": 200,
  "statusText": "OK"
}
```

### 9. 考え方

- migration：DB構造変更
- API：通常データ操作
- local DB：schema / RLS / migration確認用
- remote DB：実運用データ
- `foods` テーブルは作成済みなので、ここでは `select` / `insert` の確認だけ行う

## メモ
- useRuntimeConfigは`composable`など特定ディレクトリに自動で読み込まれる。
- `useSupabase.ts`では、runtimeConfigからキーを取得してきて、それを用いて認証済みクライアントを作る。基本このやり方で良さそう。
  - このクライアントに、`from.select`などが含まれている。
- JSONで戻ってくるAIのレスポンスも、想定して型を作っておかないといけない。