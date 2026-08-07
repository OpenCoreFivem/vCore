import { reactive } from 'vue'

export const theme = reactive({
    accent: '#5946fc',
    unit: 'MPH',
    logo: `${import.meta.env.BASE_URL}img/logo.png`
})

export function setUnit(unit) {
    theme.unit = unit
}

export function setLogo(url) {
    if (url) theme.logo = url
}

function hexToRgb(hex) {
    let value = hex.replace('#', '')
    if (value.length === 3) value = value.split('').map((c) => c + c).join('')
    const n = parseInt(value, 16)
    return [(n >> 16) & 255, (n >> 8) & 255, n & 255]
}

export function applyAccent(hex) {
    if (!hex || !/^#?[0-9a-fA-F]{3,8}$/.test(hex)) return
    theme.accent = hex
    const [r, g, b] = hexToRgb(hex)
    const root = document.documentElement.style
    root.setProperty('--vc-accent', hex)
    root.setProperty('--vc-accent-hi', hex)
    root.setProperty('--vc-accent-soft', `rgba(${r},${g},${b},0.16)`)
    root.setProperty('--vc-accent-line', `rgba(${r},${g},${b},0.42)`)
}
