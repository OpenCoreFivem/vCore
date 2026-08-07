<script setup>
import { reactive, ref } from 'vue'
import Icon from '../icons/Icon.vue'
import Toggle from './Toggle.vue'

const emit = defineEmits(['save', 'discard'])

const snap = ref(true)
const grid = ref(true)
const step = 20

const defaults = [
    { key: 'map', label: 'Minimap', x: 24, y: 560, w: 260, h: 130, locked: true },
    { key: 'location', label: 'Location', x: 300, y: 528, w: 210, h: 34 },
    { key: 'player', label: 'Player Info', x: 300, y: 572, w: 210, h: 118 },
    { key: 'notify', label: 'Notifications', x: 1180, y: 300, w: 270, h: 66 },
    { key: 'voice', label: 'Voice', x: 1330, y: 620, w: 120, h: 44 },
    { key: 'speedo', label: 'Speedometer', x: 1210, y: 560, w: 200, h: 90 }
]

const widgets = reactive(defaults.map((w) => ({ ...w })))
let active = null
let offset = { x: 0, y: 0 }

function place(value) {
    return snap.value ? Math.round(value / step) * step : Math.round(value)
}

function onMove(event) {
    if (!active) return
    active.x = place(event.clientX - offset.x)
    active.y = place(event.clientY - offset.y)
}

function onUp() {
    active = null
    window.removeEventListener('mousemove', onMove)
    window.removeEventListener('mouseup', onUp)
}

function onDown(event, widget) {
    if (widget.locked) return
    active = widget
    offset = { x: event.clientX - widget.x, y: event.clientY - widget.y }
    window.addEventListener('mousemove', onMove)
    window.addEventListener('mouseup', onUp)
}

let resizing = null
let rStart = { x: 0, y: 0, w: 0, h: 0 }

function onResizeMove(event) {
    if (!resizing) return
    resizing.w = Math.max(80, place(rStart.w + (event.clientX - rStart.x)))
    resizing.h = Math.max(30, place(rStart.h + (event.clientY - rStart.y)))
}

function onResizeUp() {
    resizing = null
    window.removeEventListener('mousemove', onResizeMove)
    window.removeEventListener('mouseup', onResizeUp)
}

function onResizeDown(event, widget) {
    event.stopPropagation()
    resizing = widget
    rStart = { x: event.clientX, y: event.clientY, w: widget.w, h: widget.h }
    window.addEventListener('mousemove', onResizeMove)
    window.addEventListener('mouseup', onResizeUp)
}

function reset() {
    defaults.forEach((d, i) => { widgets[i].x = d.x; widgets[i].y = d.y; widgets[i].w = d.w; widgets[i].h = d.h })
}
</script>

<template>
    <div class="vc-move">
        <div v-if="grid" class="vc-move__grid" />

        <div
            v-for="widget in widgets"
            :key="widget.key"
            class="vc-move__widget"
            :class="{ 'is-locked': widget.locked }"
            :style="{ left: widget.x + 'px', top: widget.y + 'px', width: widget.w + 'px', height: widget.h + 'px' }"
            @mousedown="onDown($event, widget)"
        >
            <Icon :name="widget.locked ? 'badge' : 'move'" :size="15" :stroke="1.8" />
            <span>{{ widget.label }}</span>
            <span v-if="widget.locked" class="vc-move__tag">Locked</span>
            <span v-else class="vc-move__resize" @mousedown="onResizeDown($event, widget)" />
        </div>

        <div class="vc-move__toolbar">
            <label class="vc-move__opt"><Toggle v-model="snap" /> Snap</label>
            <label class="vc-move__opt"><Toggle v-model="grid" /> Grid</label>
            <span class="vc-move__sep" />
            <button class="vc-move__btn" @click="reset">Reset</button>
            <button class="vc-move__btn vc-move__btn--ghost" @click="emit('discard')">Discard</button>
            <button class="vc-move__btn vc-move__btn--accent" @click="emit('save')">Save Layout</button>
        </div>
    </div>
</template>

<style scoped>
.vc-move { position: fixed; inset: 0; background: rgba(6, 6, 8, 0.55); backdrop-filter: blur(2px); overflow: hidden; }

.vc-move__grid {
    position: absolute; inset: 0; pointer-events: none;
    background-image:
        linear-gradient(rgba(255, 255, 255, 0.045) 1px, transparent 1px),
        linear-gradient(90deg, rgba(255, 255, 255, 0.045) 1px, transparent 1px);
    background-size: 20px 20px;
}

.vc-move__widget {
    position: absolute; display: flex; align-items: center; justify-content: center; gap: 8px;
    border-radius: var(--vc-radius-sm); border: 2px dashed var(--vc-accent-line);
    background: var(--vc-accent-soft); color: var(--vc-text);
    font-size: 13px; font-weight: 700; cursor: grab; user-select: none;
}
.vc-move__widget:active { cursor: grabbing; border-color: var(--vc-accent); }
.vc-move__widget.is-locked { cursor: not-allowed; border-style: solid; border-color: var(--vc-border); background: rgba(255, 255, 255, 0.05); color: var(--vc-text-dim); }
.vc-move__tag { font-size: 10px; font-weight: 700; letter-spacing: 0.06em; text-transform: uppercase; color: var(--vc-text-faint); }
.vc-move__resize { position: absolute; right: 3px; bottom: 3px; width: 14px; height: 14px; border-right: 2px solid var(--vc-accent-hi); border-bottom: 2px solid var(--vc-accent-hi); border-bottom-right-radius: 4px; cursor: nwse-resize; }

.vc-move__toolbar {
    position: absolute; left: 50%; bottom: 34px; transform: translateX(-50%);
    display: flex; align-items: center; gap: 12px; padding: 10px 14px;
    border-radius: var(--vc-radius); border: var(--vc-stroke); background: var(--vc-surface);
    box-shadow: var(--vc-shadow); backdrop-filter: blur(14px);
}
.vc-move__opt { display: inline-flex; align-items: center; gap: 8px; font-size: 12.5px; font-weight: 700; color: var(--vc-text-dim); cursor: pointer; }
.vc-move__sep { width: 1px; height: 26px; background: var(--vc-hairline); }
.vc-move__btn { height: 36px; padding: 0 16px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface-2); color: var(--vc-text); font-family: var(--vc-font); font-size: 13px; font-weight: 700; cursor: pointer; }
.vc-move__btn--ghost { color: var(--vc-text-dim); }
.vc-move__btn--accent { background: var(--vc-accent); border-color: var(--vc-accent); }
.vc-move__btn:active { transform: translateY(1px); }
</style>
