<script setup lang="ts">
import { graphql } from '@/gql'
import { useSessionStore } from '@/stores/session'
import { useQuery } from '@urql/vue'
import { storeToRefs } from 'pinia'
import { computed } from 'vue'
import { useRouter } from 'vue-router'

const router = useRouter()
const session = useSessionStore()
const { user } = storeToRefs(session)

// we are still fetching all Tours and filtering them locally
const UserToursQuery = graphql(`
  query UserToursQuery {
    tours {
      id
      title
      user {
        id
      }
    }
  }
`)

const { data } = useQuery({ query: UserToursQuery })

const userTours = computed(() => {
  return data.value?.tours.filter((tour) => tour.user.id == user.value?.id.toString())
})

function handleLogout() {
  session.logout()
  router.replace({ name: 'Login' })
}
</script>

<template>
  <div>
    <h1>{{ user?.display_name }}</h1>
    <p className="muted">{{ user?.email }} · {{ user?.role }}</p>
    <h2>Mina turer ({{ userTours?.length }})</h2>
    <ul className="list">
      <li v-for="tour in userTours" :key="tour.id">{{ tour.title }}</li>
    </ul>
    <button @click="handleLogout">Logga ut</button>
  </div>
</template>

<style lang="css" scoped>
button {
  background: '#2f6fed';
  color: 'white';
  border: 0;
  padding: '8px 14px';
}
</style>
