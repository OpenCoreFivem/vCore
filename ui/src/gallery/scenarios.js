import Announcement from '../components/Announcement.vue'
import Modal from '../components/Modal.vue'
import DutyModal from '../components/DutyModal.vue'
import Notifications from '../components/Notifications.vue'
import Diamond from '../components/Diamond.vue'
import Greenzone from '../components/Greenzone.vue'
import Location from '../components/Location.vue'
import Dropdown from '../components/Dropdown.vue'
import Calendar from '../components/Calendar.vue'
import ColorPicker from '../components/ColorPicker.vue'
import Time from '../components/Time.vue'
import Watermark from '../components/Watermark.vue'
import PlayerTag from '../components/PlayerTag.vue'
import InfoCard from '../components/InfoCard.vue'
import Hud from '../components/Hud.vue'
import HudSettings from '../components/HudSettings.vue'
import Scoreboard from '../components/Scoreboard.vue'
import Speedometer from '../components/Speedometer.vue'
import Checkbox from '../components/Checkbox.vue'
import Slider from '../components/Slider.vue'
import DeathScreen from '../components/DeathScreen.vue'

export const scenarios = [
    {
        id: 'hud',
        label: 'HUD',
        icon: 'grid',
        component: Hud,
        scenes: [
            { name: 'Full', props: {} },
            { name: 'Move mode', props: { moveMode: true } }
        ]
    },
    {
        id: 'scoreboard',
        label: 'Scoreboard',
        icon: 'user',
        component: Scoreboard,
        scenes: [{ name: 'Default', props: {} }]
    },
    {
        id: 'deathscreen',
        label: 'Death Screen',
        icon: 'alert',
        component: DeathScreen,
        scenes: [
            { name: 'Bleeding out', props: { remaining: 184, status: 'You have been critically wounded' } },
            { name: 'EMS notified', props: { remaining: 42, distressCooldown: 55, status: 'Waiting for medical assistance' } },
            { name: 'Pick location', props: { canRespawn: true, locations: ['Los Santos', 'Paleto Bay', 'Sandy Shores'], status: 'You can now be transported to a hospital' } },
            { name: 'Respawning', props: { respawning: true } }
        ]
    },
    {
        id: 'hudsettings',
        label: 'HUD Settings',
        icon: 'gear',
        component: HudSettings,
        scenes: [{ name: 'Default', props: {} }]
    },
    {
        id: 'announcement',
        label: 'Announcement',
        icon: 'announcement',
        component: Announcement,
        scenes: [
            { name: 'Default', props: { message: 'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the standard ever since 1966.' } },
            { name: 'Short', props: { message: 'Server restart in 10 minutes.' } }
        ]
    },
    {
        id: 'modal',
        label: 'Modal',
        icon: 'modal',
        component: Modal,
        scenes: [
            { name: 'Callsign', props: { fields: [{ type: 'text', label: 'Callsign', placeholder: '' }], confirmText: 'Go On Duty' } },
            { name: 'All fields', props: { title: 'Create', fields: [
                { type: 'text', label: 'Name', placeholder: 'John Doe' },
                { type: 'number', label: 'Age', placeholder: '21' },
                { type: 'select', label: 'Department', options: ['Police', 'Sheriff', 'EMS'] },
                { type: 'slider', label: 'Volume', min: 0, max: 100, step: 5, default: 60 },
                { type: 'checkbox', label: 'Agree to rules' },
                { type: 'date', label: 'Hire Date' },
                { type: 'time', label: 'Shift Start' },
                { type: 'color', label: 'Gang Color' },
                { type: 'textarea', label: 'Notes', placeholder: 'Optional notes...' }
            ] } }
        ]
    },
    {
        id: 'duty',
        label: 'Duty Modal',
        icon: 'duty',
        component: DutyModal,
        scenes: [{ name: 'Clock On', props: {} }]
    },
    {
        id: 'notifications',
        label: 'Notifications',
        icon: 'bell',
        component: Notifications,
        scenes: [
            { name: 'Info', props: { type: 'info', title: 'Dispatch', message: 'New call assigned to your unit.' } },
            { name: 'Success', props: { type: 'success', title: 'On Duty', message: 'You are now clocked in as SAST.' } },
            { name: 'Error', props: { type: 'error', title: 'Denied', message: 'You do not have permission for that.' } }
        ]
    },
    {
        id: 'modal-calendar',
        label: 'Calendar',
        icon: 'calendar',
        component: Calendar,
        scenes: [{ name: 'Default', props: {} }]
    },
    {
        id: 'colorpicker',
        label: 'Color Picker',
        icon: 'color',
        component: ColorPicker,
        scenes: [{ name: 'Default', props: {} }]
    },
    {
        id: 'time',
        label: 'Time Picker',
        icon: 'clock',
        component: Time,
        scenes: [{ name: 'Default', props: {} }]
    },
    {
        id: 'dropdown',
        label: 'Dropdown',
        icon: 'dropdown',
        component: Dropdown,
        scenes: [{ name: 'Departments', props: { label: 'Department', options: ['Police', 'Sheriff', 'EMS', 'Dispatch', 'Staff'] } }]
    },
    {
        id: 'checkbox',
        label: 'Checkbox',
        icon: 'check',
        component: Checkbox,
        scenes: [
            { name: 'On', props: { label: 'Agree to the rules', modelValue: true } },
            { name: 'Off', props: { label: 'Remember me', modelValue: false } }
        ]
    },
    {
        id: 'slider',
        label: 'Slider',
        icon: 'dropdown',
        component: Slider,
        scenes: [{ name: 'Volume', props: { label: 'Volume', modelValue: 60, min: 0, max: 100, step: 5 } }]
    },
    {
        id: 'speedometer',
        label: 'Speedometer',
        icon: 'grid',
        component: Speedometer,
        scenes: [
            { name: 'City', props: { speed: 42, unit: 'MPH' } },
            { name: 'No belt', props: { speed: 88, unit: 'MPH', belt: false } },
            { name: 'Low fuel', props: { speed: 24, unit: 'MPH', fuel: 12 } }
        ]
    },
    {
        id: 'diamond',
        label: 'Diamond',
        icon: 'diamond',
        component: Diamond,
        scenes: [
            { name: 'Icon', props: { color: 'var(--vc-blue)', size: 40, icon: 'pin' } },
            { name: 'Green', props: { color: 'var(--vc-green)', size: 40, icon: 'zone' } },
            { name: 'Plain', props: { color: 'var(--vc-accent)', size: 40 } }
        ]
    },
    {
        id: 'greenzone',
        label: 'Greenzone',
        icon: 'zone',
        component: Greenzone,
        scenes: [
            { name: 'Greenzone', props: { label: 'Greenzone', color: 'var(--vc-green)' } },
            { name: 'Red Zone', props: { label: 'Red Zone', color: 'var(--vc-red)' } }
        ]
    },
    {
        id: 'location',
        label: 'Location',
        icon: 'pin',
        component: Location,
        scenes: [{ name: 'Default', props: {} }]
    },
    {
        id: 'playertag',
        label: 'Player Info',
        icon: 'user',
        component: PlayerTag,
        scenes: [
            { name: 'Default', props: {} },
            { name: 'Real only', props: { playerName: 'Luckyz', playerId: 102, headtag: 'Staff', gangtag: 'N/A', aop: '', prios: [] } }
        ]
    },
    {
        id: 'infocard',
        label: 'Info Card',
        icon: 'modal',
        component: InfoCard,
        scenes: [
            { name: 'Single', props: { items: [{ icon: 'zone', label: 'Priority', value: 'Available', color: 'var(--vc-green)' }] } },
            { name: 'Pair', props: { items: [{ icon: 'hexagon', label: 'Headtag', value: 'Staff', color: 'var(--vc-accent-hi)' }, { icon: 'zone', label: 'Gangtag', value: 'N/A', color: 'var(--vc-green)' }] } }
        ]
    },
    {
        id: 'watermark',
        label: 'Watermark',
        icon: 'hexagon',
        component: Watermark,
        scenes: [{ name: 'Default', props: {} }]
    }
]
