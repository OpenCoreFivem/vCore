<script setup>
import { computed } from 'vue'
import Diamond from './Diamond.vue'
import PlayerTag from './PlayerTag.vue'
import Speedometer from './Speedometer.vue'
import Logo from '../icons/Logo.vue'
import Icon from '../icons/Icon.vue'
import { theme } from '../nui/theme.js'

const props = defineProps({
    speed: { type: Number, default: 42 },
    unit: { type: String, default: '' },
    engine: { type: Boolean, default: true },
    belt: { type: Boolean, default: true },
    fuel: { type: Number, default: 68 },
    inVehicle: { type: Boolean, default: true },
    street: { type: String, default: 'St Alta St / Vespucci Blvd' },
    postal: { type: String, default: '7950' },
    zone: { type: String, default: 'W' },
    zoneLabel: { type: String, default: 'Greenzone' },
    alert: { type: String, default: 'Peacetime 5m' },
    playerId: { type: [Number, String], default: 102 },
    playerName: { type: String, default: 'Luckyz' },
    headtag: { type: String, default: 'Staff' },
    gangtag: { type: String, default: 'N/A' },
    aop: { type: String, default: 'Blaine County' },
    prios: {
        type: Array,
        default: () => [
            { label: 'Los Santos', value: 'Available', color: 'var(--vc-green)' },
            { label: 'Blaine County', value: 'Available', color: 'var(--vc-green)' }
        ]
    },
    health: { type: Number, default: 82 },
    armor: { type: Number, default: 45 },
    voiceActive: { type: Boolean, default: false },
    elements: {
        type: Object,
        default: () => ({ peacetime: true, greenzone: true, location: true, postal: true, vitals: true, player: true, voice: false, speedo: true, watermark: true })
    },
    positions: { type: Object, default: () => ({}) },
    moveMode: { type: Boolean, default: false }
})

const emit = defineEmits(['move', 'save', 'discard', 'reset'])

const SEGMENTS = 16

function segs(pct) {
    const filled = Math.round((Math.max(0, Math.min(100, pct)) / 100) * SEGMENTS)
    return Array.from({ length: SEGMENTS }, (_, i) => i < filled)
}
const healthSegs = computed(() => segs(props.health))
const armorSegs = computed(() => segs(props.armor))

function pos(key) {
    const p = props.positions[key]
    if (!p) return {}
    return { left: p.x + 'vw', top: p.y + 'vh', right: 'auto', bottom: 'auto' }
}

function clamp(v, a, b) {
    return Math.max(a, Math.min(b, v))
}

let drag = null

function onDrag(event) {
    if (!drag) return
    const dx = ((event.clientX - drag.startX) / window.innerWidth) * 100
    const dy = ((event.clientY - drag.startY) / window.innerHeight) * 100
    emit('move', { key: drag.key, x: clamp(drag.baseX + dx, 0, 96), y: clamp(drag.baseY + dy, 0, 96) })
}

function endDrag() {
    drag = null
    window.removeEventListener('mousemove', onDrag)
    window.removeEventListener('mouseup', endDrag)
}

function startDrag(key, event) {
    if (!props.moveMode) return
    const el = event.currentTarget
    const rect = el.getBoundingClientRect()
    const baseX = (rect.left / window.innerWidth) * 100
    const baseY = (rect.top / window.innerHeight) * 100
    drag = { key, startX: event.clientX, startY: event.clientY, baseX, baseY }
    window.addEventListener('mousemove', onDrag)
    window.addEventListener('mouseup', endDrag)
}
</script>

<template>
    <div class="vc-hud-root" :class="{ 'is-move': moveMode }">
        <div v-if="moveMode" class="vc-hud-move__scrim" />

        <div
            v-if="elements.peacetime || moveMode"
            class="vc-hud-el vc-hud-el--peacetime"
            :class="{ 'is-move': moveMode }"
            :style="pos('peacetime')"
            @mousedown="startDrag('peacetime', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Peacetime</span>
            <div class="vc-hud__ind">
                <Diamond :color="'#f5a742'" :size="22" icon="alert" :icon-color="'rgba(0,0,0,0.6)'" />
                <span class="vc-hud__label">{{ alert || 'Peacetime' }}</span>
            </div>
        </div>

        <div
            v-if="elements.greenzone || moveMode"
            class="vc-hud-el vc-hud-el--greenzone"
            :class="{ 'is-move': moveMode }"
            :style="pos('greenzone')"
            @mousedown="startDrag('greenzone', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Greenzone</span>
            <div class="vc-hud__ind">
                <Diamond :color="'var(--vc-green)'" :size="22" icon="zone" :icon-color="'rgba(0,0,0,0.55)'" />
                <span class="vc-hud__label">{{ zoneLabel || 'Greenzone' }}</span>
            </div>
        </div>

        <div
            v-if="elements.location || moveMode"
            class="vc-hud-el vc-hud-el--location"
            :class="{ 'is-move': moveMode }"
            :style="pos('location')"
            @mousedown="startDrag('location', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Location</span>
            <div class="vc-hud__loc-row">
                <Diamond :color="'var(--vc-accent)'" :size="22" icon="pin" />
                <span class="vc-hud__street">{{ street || (moveMode ? 'Street Name' : '') }}</span>
            </div>
        </div>

        <div
            v-if="elements.postal || moveMode"
            class="vc-hud-el vc-hud-el--postal"
            :class="{ 'is-move': moveMode }"
            :style="pos('postal')"
            @mousedown="startDrag('postal', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Postal</span>
            <span class="vc-hud__postal">
                <span class="vc-hud__zone">{{ zone || 'W' }}</span>{{ postal || '0000' }}
            </span>
        </div>

        <div
            v-if="elements.vitals || moveMode"
            class="vc-hud-el vc-hud-el--vitals"
            :class="{ 'is-move': moveMode }"
            :style="pos('vitals')"
            @mousedown="startDrag('vitals', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Health</span>
            <div class="vc-hud__vital">
                <Icon name="heart" :size="14" :stroke="1.9" />
                <div class="vc-hud__segs">
                    <span v-for="(on, i) in healthSegs" :key="'h' + i" class="vc-hud__seg" :class="{ 'is-health': on }" />
                </div>
            </div>
            <div class="vc-hud__vital">
                <Icon name="badge" :size="14" :stroke="1.9" />
                <div class="vc-hud__segs">
                    <span v-for="(on, i) in armorSegs" :key="'a' + i" class="vc-hud__seg" :class="{ 'is-armor': on }" />
                </div>
            </div>
        </div>

        <div
            v-if="elements.player || moveMode"
            class="vc-hud-el vc-hud-el--player"
            :class="{ 'is-move': moveMode }"
            :style="pos('player')"
            @mousedown="startDrag('player', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Player Info</span>
            <PlayerTag :player-id="playerId" :player-name="playerName" :headtag="headtag" :gangtag="gangtag" :aop="aop" :prios="prios" />
        </div>

        <div
            v-if="elements.voice && (voiceActive || moveMode)"
            class="vc-hud-el vc-hud-el--voice"
            :class="{ 'is-move': moveMode }"
            :style="pos('voice')"
            @mousedown="startDrag('voice', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Voice</span>
            <div class="vc-hud__voice" :class="{ 'is-talking': voiceActive }"><Icon name="chat" :size="16" :stroke="1.8" /></div>
        </div>

        <div
            v-if="elements.speedo && (inVehicle || moveMode)"
            class="vc-hud-el vc-hud-el--speedo"
            :class="{ 'is-move': moveMode }"
            :style="pos('speedo')"
            @mousedown="startDrag('speedo', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Speedometer</span>
            <Speedometer :speed="speed" :unit="unit || theme.unit" :engine="engine" :belt="belt" :fuel="fuel" />
        </div>

        <div
            v-if="elements.watermark || moveMode"
            class="vc-hud-el vc-hud-el--watermark"
            :class="{ 'is-move': moveMode }"
            :style="pos('watermark')"
            @mousedown="startDrag('watermark', $event)"
        >
            <span v-if="moveMode" class="vc-hud-el__tag"><Icon name="move" :size="13" :stroke="1.8" />Watermark</span>
            <div class="vc-hud__watermark"><Logo :size="46" /></div>
        </div>

        <div v-if="moveMode" class="vc-hud-move__bar">
            <span class="vc-hud-move__hint">Drag elements to reposition</span>
            <span class="vc-hud-move__sep" />
            <button class="vc-hud-move__btn" @click="emit('reset')">Reset</button>
            <button class="vc-hud-move__btn vc-hud-move__btn--ghost" @click="emit('discard')">Discard</button>
            <button class="vc-hud-move__btn vc-hud-move__btn--accent" @click="emit('save')">Save Layout</button>
        </div>
    </div>
</template>

<style scoped>
.vc-hud-root {
    position: fixed; inset: 0; pointer-events: none;
    --vc-map-left: 22px;
    --vc-map-bottom: 62px;
    --vc-map-w: 320px;
    --vc-map-h: 176px;
}

.vc-hud-move__scrim { position: fixed; inset: 0; z-index: 1; background: rgba(6, 6, 8, 0.45); pointer-events: auto; }

.vc-hud-el { position: fixed; z-index: 2; }
.vc-hud-el--peacetime { left: var(--vc-map-left); bottom: calc(var(--vc-map-bottom) + var(--vc-map-h) + 74px); }
.vc-hud-el--greenzone { left: var(--vc-map-left); bottom: calc(var(--vc-map-bottom) + var(--vc-map-h) + 44px); }
.vc-hud-el--location { left: var(--vc-map-left); bottom: calc(var(--vc-map-bottom) + var(--vc-map-h) + 12px); }
.vc-hud-el--postal { left: calc(var(--vc-map-left) + var(--vc-map-w) - 78px); bottom: calc(var(--vc-map-bottom) + var(--vc-map-h) - 34px); }
.vc-hud-el--vitals { left: var(--vc-map-left); bottom: calc(var(--vc-map-bottom) - 34px); width: var(--vc-map-w); }
.vc-hud-el--player { left: calc(var(--vc-map-left) + var(--vc-map-w) + 16px); bottom: var(--vc-map-bottom); }
.vc-hud-el--voice { left: calc(var(--vc-map-left) + var(--vc-map-w) - 34px); bottom: calc(var(--vc-map-bottom) + var(--vc-map-h) + 44px); }
.vc-hud-el--speedo { right: 26px; bottom: 84px; }
.vc-hud-el--watermark { right: 26px; bottom: 22px; }

.vc-hud-el.is-move {
    pointer-events: auto; cursor: grab; user-select: none;
    outline: 2px dashed var(--vc-accent-line); outline-offset: 8px; border-radius: 8px;
}
.vc-hud-el.is-move:active { cursor: grabbing; outline-color: var(--vc-accent); }
.vc-hud-el__tag {
    position: absolute; top: -26px; left: 0;
    display: inline-flex; align-items: center; gap: 6px;
    padding: 3px 8px; border-radius: 6px; white-space: nowrap;
    background: var(--vc-accent); color: #fff;
    font-size: 11px; font-weight: 700;
}

.vc-hud__ind { display: inline-flex; align-items: center; gap: 10px; }
.vc-hud__label { font-size: 14px; font-weight: 700; color: #fff; text-shadow: 0 2px 8px rgba(0,0,0,.6); }
.vc-hud__loc-row { display: inline-flex; align-items: center; gap: 10px; }
.vc-hud__street { font-size: 13px; font-weight: 700; color: #fff; text-shadow: 0 2px 8px rgba(0,0,0,.6); }
.vc-hud__postal {
    display: inline-flex; align-items: center; gap: 7px;
    padding: 4px 10px 4px 4px; border-radius: 9px;
    background: rgba(12, 13, 16, 0.9); border: var(--vc-stroke);
    font-size: 13px; font-weight: 700; color: #fff;
}
.vc-hud__zone {
    display: inline-flex; align-items: center; justify-content: center;
    min-width: 20px; height: 20px; padding: 0 5px; border-radius: 6px;
    background: var(--vc-accent); font-size: 11px; font-weight: 700;
}

.vc-hud__voice { display: inline-flex; align-items: center; justify-content: center; width: 34px; height: 34px; border-radius: 9px; background: rgba(12, 13, 16, 0.85); border: var(--vc-stroke); color: var(--vc-text-faint); }
.vc-hud__voice.is-talking { color: var(--vc-green); border-color: var(--vc-green); }

.vc-hud__vital { display: flex; align-items: center; gap: 8px; color: #fff; }
.vc-hud__vital + .vc-hud__vital { margin-top: 6px; }
.vc-hud__segs { display: flex; gap: 3px; flex: 1; }
.vc-hud__seg { flex: 1; height: 6px; border-radius: 2px; background: rgba(255, 255, 255, 0.14); }
.vc-hud__seg.is-health { background: #2dd4bf; box-shadow: 0 0 6px rgba(45, 212, 191, 0.5); }
.vc-hud__seg.is-armor { background: var(--vc-blue); box-shadow: 0 0 6px rgba(59, 130, 246, 0.5); }

.vc-hud__watermark { filter: drop-shadow(0 3px 10px rgba(0, 0, 0, 0.55)); opacity: 0.72; }

.vc-hud-move__bar {
    position: fixed; z-index: 3; left: 50%; bottom: 34px; transform: translateX(-50%);
    display: flex; align-items: center; gap: 12px; padding: 10px 14px; pointer-events: auto;
    border-radius: var(--vc-radius); border: var(--vc-stroke); background: var(--vc-surface);
    box-shadow: var(--vc-shadow);
}
.vc-hud-move__hint { font-size: 12.5px; font-weight: 600; color: var(--vc-text-dim); }
.vc-hud-move__sep { width: 1px; height: 24px; background: var(--vc-hairline); }
.vc-hud-move__btn { height: 36px; padding: 0 16px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface-2); color: var(--vc-text); font-family: var(--vc-font); font-size: 13px; font-weight: 700; cursor: pointer; }
.vc-hud-move__btn--ghost { color: var(--vc-text-dim); }
.vc-hud-move__btn--accent { background: var(--vc-accent); border-color: var(--vc-accent); }
.vc-hud-move__btn:active { transform: translateY(1px); }
</style>
