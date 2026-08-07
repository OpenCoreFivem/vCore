<script setup>
import { ref, computed } from 'vue'
import { scenarios } from './scenarios.js'
import Icon from '../icons/Icon.vue'

const activeId = ref(scenarios[0].id)
const sceneIndex = ref(0)
const token = ref(1)

const active = computed(() => scenarios.find((item) => item.id === activeId.value))
const scene = computed(() => active.value.scenes[sceneIndex.value])

function selectComponent(id) {
    activeId.value = id
    sceneIndex.value = 0
    token.value += 1
}

function selectScene(index) {
    sceneIndex.value = index
    token.value += 1
}

function replay() {
    token.value += 1
}
</script>

<template>
    <div class="gallery">
        <nav class="gallery__rail">
            <button
                v-for="item in scenarios"
                :key="item.id"
                class="gallery__rail-btn"
                :class="{ 'is-active': item.id === activeId }"
                :title="item.label"
                @click="selectComponent(item.id)"
            >
                <Icon :name="item.icon" :size="20" />
            </button>
        </nav>

        <aside class="gallery__panel">
            <header class="gallery__head">
                <h1 class="gallery__title">{{ active.label }}</h1>
                <p class="gallery__sub">Scenarios</p>
            </header>
            <ul class="gallery__scenes">
                <li v-for="(item, index) in active.scenes" :key="item.name">
                    <button
                        class="gallery__scene"
                        :class="{ 'is-active': index === sceneIndex }"
                        @click="selectScene(index)"
                    >
                        {{ item.name }}
                    </button>
                </li>
            </ul>
            <button class="gallery__replay" @click="replay">
                <Icon name="play" :size="15" />
                Replay
            </button>
        </aside>

        <main class="gallery__stage">
            <component :is="active.component" v-bind="scene.props" :token="token" />
        </main>
    </div>
</template>

<style scoped>
.gallery {
    display: grid;
    grid-template-columns: 64px 240px 1fr;
    height: 100%;
    background:
        radial-gradient(120% 90% at 50% 0%, #1b1d22 0%, #0c0d10 55%, #070709 100%);
    color: var(--vc-text);
}

.gallery__rail {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 10px;
    padding: 16px 0;
    border-right: 1px solid rgba(255, 255, 255, 0.06);
    background: rgba(0, 0, 0, 0.25);
}

.gallery__rail-btn {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 40px;
    height: 40px;
    border-radius: 12px;
    border: 1px solid var(--vc-border);
    background: var(--vc-surface);
    color: var(--vc-text-dim);
    cursor: pointer;
    transition: color 0.2s var(--vc-ease), border-color 0.2s var(--vc-ease);
}

.gallery__rail-btn.is-active {
    color: var(--vc-accent);
    border-color: var(--vc-border-strong);
}

.gallery__panel {
    display: flex;
    flex-direction: column;
    gap: 18px;
    padding: 24px 20px;
    border-right: 1px solid rgba(255, 255, 255, 0.06);
}

.gallery__head {
    display: flex;
    flex-direction: column;
    gap: 3px;
}

.gallery__title {
    font-size: 18px;
    font-weight: 700;
}

.gallery__sub {
    font-size: 11px;
    font-weight: 500;
    letter-spacing: 0.09em;
    text-transform: uppercase;
    color: var(--vc-text-faint);
}

.gallery__scenes {
    display: flex;
    flex-direction: column;
    gap: 6px;
    list-style: none;
}

.gallery__scene {
    width: 100%;
    text-align: left;
    padding: 10px 12px;
    border-radius: var(--vc-radius-sm);
    border: 1px solid transparent;
    background: transparent;
    color: var(--vc-text-dim);
    font-family: var(--vc-font);
    font-size: 13px;
    font-weight: 500;
    cursor: pointer;
    transition: background 0.2s var(--vc-ease), color 0.2s var(--vc-ease);
}

.gallery__scene.is-active {
    background: var(--vc-surface);
    border-color: var(--vc-border);
    color: var(--vc-text);
}

.gallery__replay {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    align-self: flex-start;
    margin-top: auto;
    padding: 9px 14px;
    border-radius: var(--vc-radius-sm);
    border: 1px solid var(--vc-border);
    background: var(--vc-surface);
    color: var(--vc-text);
    font-family: var(--vc-font);
    font-size: 13px;
    font-weight: 500;
    cursor: pointer;
}

.gallery__stage {
    position: relative;
    overflow: hidden;
    display: flex;
    align-items: center;
    justify-content: center;
    transform: translateZ(0);
}
</style>
