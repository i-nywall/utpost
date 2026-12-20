import { useSessionStore } from '@/stores/session'
import { createRouter, createWebHistory } from 'vue-router'
const router = createRouter({
  history: createWebHistory(import.meta.env.BASE_URL),
  routes: [
    {
      path: '/',
      name: 'Home',
      component: () => import('@/views/HomeView.vue'),
    },
    {
      path: '/guider',
      name: 'Guides',
      component: () => import('@/views/GuidesView.vue'),
    },
    {
      path: '/guider/:slug',
      name: 'GuideDetail',
      props: true,
      component: () => import('@/views/GuideDetailView.vue'),
    },
    {
      path: '/turer',
      name: 'Tours',
      component: () => import('@/views/ToursView.vue'),
    },
    {
      path: '/turer/:id',
      name: 'TourDetail',
      props: true,
      component: () => import('@/views/TourDetailView.vue'),
    },
    {
      path: '/login',
      name: 'Login',
      meta: { guestOnly: true },
      component: () => import('@/views/LoginView.vue'),
    },
    {
      path: '/profil',
      name: 'Profile',
      meta: { requiresAuth: true },
      component: () => import('@/views/ProfileView.vue'),
    },
  ],
})

router.beforeEach((to) => {
  const session = useSessionStore()

  if (to.meta.requiresAuth && !session.isLoggedIn) {
    return { name: 'Login', query: { redirect: to.fullPath } }
  }
  if (to.meta.guestOnly && session.isLoggedIn) {
    return { name: 'Home' }
  }
})

export default router
