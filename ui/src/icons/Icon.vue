<script setup>
defineProps({
    name: { type: String, required: true },
    size: { type: [Number, String], default: 20 }
})

const paths = {
    announcement: [
        'M4 10.5v3a1 1 0 0 0 1 1h2.2l7.3 4.2a1 1 0 0 0 1.5-.9V6.2a1 1 0 0 0-1.5-.9L7.2 9.5H5a1 1 0 0 0-1 1Z',
        'M7.8 15v2.6a2 2 0 0 0 3.8.85',
        'M19 9.4a3.2 3.2 0 0 1 0 5.2'
    ],
    play: ['M6 4.5v15l13-7.5-13-7.5Z'],
    layout: [
        'M3 6a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V6Z',
        'M3 9h18'
    ]
}
</script>

<template>
    <svg
        :width="size"
        :height="size"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        stroke-width="1.7"
        stroke-linecap="round"
        stroke-linejoin="round"
        aria-hidden="true"
    >
        <path v-for="(d, index) in paths[name]" :key="index" :d="d" />
    </svg>
</template>
