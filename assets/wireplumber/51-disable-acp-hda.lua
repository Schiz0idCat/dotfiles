alsa_monitor.rules = alsa_monitor.rules or {}

table.insert(alsa_monitor.rules, {
    matches = {
        {
            { "device.name", "equals", "alsa_card.pci-0000_00_1f.3" },
        },
    },
    apply_properties = {
        ["api.alsa.use-acp"] = false,
    },
})
