import { reactive } from 'vue'

export const state = reactive({
    announcement: { message: '', title: '', token: 0 }
})

const handlers = {
    announce(data) {
        state.announcement = {
            message: data.message || '',
            title: data.title || '',
            token: state.announcement.token + 1
        }
    }
}

window.addEventListener('message', (event) => {
    const data = event.data || {}
    const handler = handlers[data.action]
    if (handler) {
        handler(data)
    }
})

export function resourceName() {
    if (typeof window.GetParentResourceName === 'function') {
        return window.GetParentResourceName()
    }
    return 'vcore'
}

export async function fetchNui(endpoint, payload) {
    const response = await fetch(`https://${resourceName()}/${endpoint}`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(payload || {})
    })
    return response.json().catch(() => ({}))
}
