import { ref, watch } from 'vue'

const current = ref(null)
let counter = 0

export function useOpenState() {
    const id = ++counter
    const open = ref(false)

    watch(open, (value) => {
        if (value) current.value = id
    })

    watch(current, (value) => {
        if (value !== id) open.value = false
    })

    return { open }
}
