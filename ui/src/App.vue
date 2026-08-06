<script setup>
import Gallery from './gallery/Gallery.vue'
import Announcement from './components/Announcement.vue'
import { state } from './nui/bus.js'

const isDev = import.meta.env.DEV
</script>

<template>
    <Gallery v-if="isDev" />
    <Announcement
        v-else
        :message="state.announcement.message"
        :title="state.announcement.title"
        :token="state.announcement.token"
    />
</template>
