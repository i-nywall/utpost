<script setup lang="ts">
import { graphql } from '@/gql'
import { formatKm } from '@/utils/format'
import { elevationGain } from '@/utils/tour'
import { useQuery } from '@urql/vue'
import { computed } from 'vue'

const props = defineProps<{
  id: string
}>()

const TourDetailQuery = graphql(`
  query tourDetail($tourId: ID!) {
    tour(id: $tourId) {
      title
      distanceM
      logs {
        elevationM
        recordedAt
        heartRate
      }
      notes
    }
  }
`)

const { data } = useQuery({ query: TourDetailQuery, variables: () => ({ tourId: props.id }) })

const climb = computed(() => (data.value?.tour ? elevationGain(data.value.tour.logs) : 0))

const time = (iso: string) => new Date(iso).toLocaleTimeString('sv-SE')
</script>

<template>
  <div>
    <p v-if="!data?.tour"></p>
    <template v-else>
      <h1>{{ data.tour.title }}</h1>
      <p className="muted">
        {{ formatKm(data.tour.distanceM) }} km · {{ data.tour.logs.length }} mätpunkter ·
        {{ climb }} höjdmeter
      </p>
      <p v-if="data.tour.notes">{{ data.tour.notes }}</p>
      <h2>Mätpunkter</h2>
      <ol className="logs">
        <li v-for="log in data.tour.logs" :key="log.recordedAt">
          {{ time(log.recordedAt) }} · {{ log.elevationM ?? '–' }} m ·
          {{ log.heartRate ?? '–' }} slag/min
        </li>
      </ol>
    </template>
  </div>
</template>
