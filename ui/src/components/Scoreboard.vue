<script setup>
import Logo from '../icons/Logo.vue'
import Icon from '../icons/Icon.vue'
import Diamond from './Diamond.vue'

defineProps({
    serverName: { type: String, default: 'vCore City' },
    tagline: { type: String, default: 'ROLEPLAY' },
    players: {
        type: Array,
        default: () => [
            { id: 1, name: '102 | Luckyz', discord: 'Luckyz', duty: 'Off Duty', ping: 16 }
        ]
    },
    stats: {
        type: Array,
        default: () => [
            { icon: 'user', label: 'Players', value: '1 Online', color: 'var(--vc-accent)' },
            { icon: 'duty', label: 'Staff', value: '0 Online', color: 'var(--vc-accent)' },
            { icon: 'badge', label: 'Police', value: '0 Online', color: 'var(--vc-accent)' },
            { icon: 'heart', label: 'EMS', value: '0 Online', color: 'var(--vc-accent)' }
        ]
    },
    statuses: {
        type: Array,
        default: () => [
            { icon: 'bag', label: 'PACIFIC', value: 'Available', color: 'var(--vc-green)' },
            { icon: 'alert', label: 'JEWELRY', value: 'Cooldown', color: 'var(--vc-red)' },
            { icon: 'badge', label: 'FLEECA', value: 'Progress', color: '#f5a742' }
        ]
    }
})

const emit = defineEmits(['close'])
</script>

<template>
    <div class="vc-sb-layer">
        <section class="vc-sb">
            <header class="vc-sb__head">
                <div class="vc-sb__brand">
                    <Logo :size="46" />
                    <div class="vc-sb__title">
                        <span class="vc-sb__server">{{ serverName }}</span>
                        <span class="vc-sb__tag">{{ tagline }}</span>
                    </div>
                </div>
                <button class="vc-sb__close" @click="emit('close')">
                    <span class="vc-sb__close-text">Close Menu<span>ESC</span></span>
                    <span class="vc-sb__x"><Icon name="close" :size="18" :stroke="2" /></span>
                </button>
            </header>

            <div class="vc-sb__search">
                <Icon name="search" :size="18" :stroke="1.8" />
                <input type="text" placeholder="Search..." />
            </div>

            <div class="vc-sb__table">
                <div class="vc-sb__thead">
                    <span>Avatar</span><span>ID</span><span>Name</span><span>Discord</span><span>Duty</span><span>Ping</span>
                </div>
                <div class="vc-sb__rows">
                    <div v-for="player in players" :key="player.id" class="vc-sb__row">
                        <span class="vc-sb__avatar">
                            <img v-if="player.avatar" :src="player.avatar" alt="" />
                            <Icon v-else name="user" :size="20" :stroke="1.6" />
                        </span>
                        <span class="vc-sb__id">{{ player.id }}</span>
                        <span class="vc-sb__name">! {{ player.name }}</span>
                        <span class="vc-sb__muted">{{ player.discord }}</span>
                        <span class="vc-sb__muted">{{ player.duty }}</span>
                        <span class="vc-sb__ping"><span class="vc-sb__dot" />{{ player.ping }}</span>
                    </div>
                </div>
            </div>

            <footer class="vc-sb__foot">
                <div class="vc-sb__group">
                    <div v-for="stat in stats" :key="stat.label" class="vc-sb__stat">
                        <Diamond :color="stat.color" :size="34" :icon="stat.icon" :icon-color="'#fff'" />
                        <div class="vc-sb__stat-text">
                            <span class="vc-sb__stat-label">{{ stat.label }}</span>
                            <span class="vc-sb__stat-value">{{ stat.value }}</span>
                        </div>
                    </div>
                </div>

                <div class="vc-sb__group vc-sb__group--end">
                    <div v-for="status in statuses" :key="status.label" class="vc-sb__stat">
                        <Diamond :color="status.color" :size="34" :icon="status.icon" :icon-color="'rgba(0,0,0,0.6)'" />
                        <div class="vc-sb__stat-text">
                            <span class="vc-sb__stat-label">{{ status.label }}</span>
                            <span class="vc-sb__stat-value" :style="{ color: status.color }">{{ status.value }}</span>
                        </div>
                    </div>
                </div>
            </footer>
        </section>
    </div>
</template>

<style scoped>
.vc-sb-layer { position: fixed; inset: 0; display: flex; align-items: center; justify-content: center; }

.vc-sb {
    width: 1000px;
    max-width: 94%;
    border-radius: var(--vc-radius);
    border: var(--vc-stroke);
    background: rgba(14, 14, 17, 0.94);
    box-shadow: var(--vc-shadow);
    backdrop-filter: blur(18px);
    overflow: hidden;
}

.vc-sb__head { display: flex; align-items: center; justify-content: space-between; padding: 22px 26px; }
.vc-sb__brand { display: flex; align-items: center; gap: 14px; }
.vc-sb__title { display: flex; flex-direction: column; line-height: 1.1; }
.vc-sb__server { font-size: 12px; font-weight: 700; letter-spacing: 0.16em; color: var(--vc-accent-hi); text-transform: uppercase; }
.vc-sb__tag { font-size: 24px; font-weight: 700; color: var(--vc-text); }

.vc-sb__close { display: flex; align-items: center; gap: 12px; background: transparent; border: none; cursor: pointer; }
.vc-sb__close-text { display: flex; flex-direction: column; align-items: flex-end; font-size: 12px; font-weight: 700; color: var(--vc-text-dim); line-height: 1.3; }
.vc-sb__close-text span { color: var(--vc-text-faint); }
.vc-sb__x { display: inline-flex; align-items: center; justify-content: center; width: 40px; height: 40px; border-radius: 10px; border: var(--vc-stroke); background: var(--vc-surface); color: var(--vc-text); }

.vc-sb__search { display: flex; align-items: center; gap: 12px; margin: 0 26px; padding: 4px 2px 14px; border-bottom: var(--vc-stroke); color: var(--vc-text-faint); }
.vc-sb__search input { flex: 1; background: transparent; border: none; outline: none; color: var(--vc-text); font-family: var(--vc-font); font-size: 14px; }

.vc-sb__table { padding: 20px 26px 6px; }
.vc-sb__thead, .vc-sb__row { display: grid; grid-template-columns: 80px 60px 1.6fr 1fr 1fr 90px; align-items: center; }
.vc-sb__thead { padding: 0 16px 12px; }
.vc-sb__thead span { font-size: 11px; font-weight: 700; letter-spacing: 0.1em; text-transform: uppercase; color: var(--vc-text-faint); }

.vc-sb__rows { display: flex; flex-direction: column; gap: 6px; }
.vc-sb__row { padding: 12px 16px; border-radius: var(--vc-radius-sm); border: var(--vc-stroke); background: var(--vc-surface); }
.vc-sb__avatar { display: inline-flex; align-items: center; justify-content: center; width: 40px; height: 40px; border-radius: 10px; background: linear-gradient(135deg, var(--vc-accent), var(--vc-blue)); color: #fff; overflow: hidden; }
.vc-sb__avatar img { width: 100%; height: 100%; object-fit: cover; display: block; }
.vc-sb__id { font-size: 14px; font-weight: 700; color: var(--vc-text-dim); }
.vc-sb__name { font-size: 15px; font-weight: 700; color: var(--vc-text); }
.vc-sb__muted { font-size: 14px; font-weight: 500; color: var(--vc-text-dim); }
.vc-sb__ping { display: inline-flex; align-items: center; gap: 8px; font-size: 14px; font-weight: 700; color: var(--vc-green); }
.vc-sb__dot { width: 8px; height: 8px; border-radius: 50%; background: var(--vc-green); }

.vc-sb__foot { display: flex; align-items: center; gap: 22px; padding: 20px 26px; margin-top: 12px; border-top: var(--vc-stroke); }
.vc-sb__group { display: flex; align-items: center; gap: 22px; }
.vc-sb__group--end { margin-left: auto; }
.vc-sb__stat { display: flex; align-items: center; gap: 11px; }
.vc-sb__stat-text { display: flex; flex-direction: column; line-height: 1.2; }
.vc-sb__stat-label { font-size: 11px; font-weight: 700; letter-spacing: 0.06em; text-transform: uppercase; color: var(--vc-text-dim); }
.vc-sb__stat-value { font-size: 14px; font-weight: 700; color: var(--vc-text); }
.vc-sb__sep { width: 1px; height: 34px; margin-left: auto; background: var(--vc-hairline); }
.vc-sb__buttons { display: flex; gap: 10px; margin-left: auto; }
.vc-sb__btn { display: inline-flex; align-items: center; justify-content: center; width: 42px; height: 42px; border-radius: 10px; border: var(--vc-stroke); background: var(--vc-surface); color: var(--vc-text-dim); cursor: pointer; }
</style>
