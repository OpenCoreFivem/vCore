import Announcement from '../components/Announcement.vue'

export const scenarios = [
    {
        id: 'announcement',
        label: 'Announcement',
        icon: 'announcement',
        component: Announcement,
        scenes: [
            { name: 'Short', props: { message: 'Server restart in 10 minutes. Find a safe location.' } },
            { name: 'Titled', props: { title: 'Staff', message: 'Report all bugs in the support channel.' } },
            { name: 'Long', props: { message: 'Scheduled maintenance begins at 3:00 AM. Expect up to thirty minutes of downtime while updates deploy.' } }
        ]
    }
]
