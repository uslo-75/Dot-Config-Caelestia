local home = os.getenv("HOME")

-- Monitor layout: machine-specific, kept out of the repo in hypr-monitors.lua (install.sh moves existing rules there).
local monitors = io.open(home .. "/.config/caelestia/hypr-monitors.lua")
if monitors then
    monitors:close()
    require("hypr-monitors")
end

-- Keyboard and workspaces: French AZERTY top row.
hl.config({
    input = {
        kb_layout = "fr",
        kb_variant = "",
        kb_options = "",
    },
})

local azerty_ws_keys = {
    "code:10", -- &
    "code:11", -- é
    "code:12", -- "
    "code:13", -- '
    "code:14", -- (
    "code:15", -- -
    "code:16", -- è
    "code:17", -- _
    "code:18", -- ç
    "code:19", -- à
}

for i, key in ipairs(azerty_ws_keys) do
    hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + ALT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- NVIDIA variables are only exported on an NVIDIA host.
local nvidia = io.open("/proc/driver/nvidia/version")
if nvidia then
    nvidia:close()
    hl.env("LIBVA_DRIVER_NAME", "nvidia")
    hl.env("GBM_BACKEND", "nvidia-drm")
    hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
end

-- Applications.
hl.unbind("SUPER + T")
hl.bind("SUPER + T", hl.dsp.exec_cmd("kitty"))
hl.unbind("SUPER + W")
hl.bind("SUPER + W", hl.dsp.exec_cmd("zen-browser"))

-- Les applis ne peuvent pas s'agrandir d'elles-mêmes : kitty mémorise son dernier état et
-- redemande « agrandi » à chaque lancement. Le raccourci d'agrandissement marche toujours.
hl.window_rule({
    name = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

-- Jeux Hypergryph/Gryphline (Arknights: Endfield…) : le SDK ouvre une 2e fenêtre « UIPlatform »
-- (connexion, conditions d'utilisation, annonces) par-dessus le jeu. Sans règle elle est rangée en
-- mosaïque à côté du jeu : on la fait flotter, centrée au-dessus.
hl.window_rule({
    name = "hg-sdk-popup",
    match = { class = "steam_app_[0-9]+", title = "UIPlatform" },
    float = true,
    center = true,
})
-- Le jeu se comporte comme une fenêtre normale (mosaïque) : ses propres demandes de plein écran
-- sont ignorées, Super+F (ou Super+Alt+F) le met en plein écran quand on veut.
hl.window_rule({
    name = "hg-game-windowed",
    match = { class = "steam_app_[0-9]+", title = "Endfield" },
    suppress_event = "fullscreen maximize",
})

-- Vue d'ensemble des espaces de travail : miniatures des fenêtres, glisser-déposer, recherche.
hl.unbind("SUPER + TAB")
hl.bind("SUPER + TAB", hl.dsp.global("caelestia:overview"))

-- Emoji et symboles : sélecteur intégré au launcher. « code:59 » est la touche « ; » en AZERTY
-- (Super+. d'origine est inaccessible sur ce clavier : le point demande Maj).
for _, key in ipairs({ "SUPER + code:59", "SUPER + Period" }) do
    hl.unbind(key)
    hl.bind(key, hl.dsp.global("caelestia:emoji"))
end

-- Minuteur et outils de capture du shell. Super+Maj+C lançait hyprpicker seul : la pipette du
-- shell copie aussi la couleur, l'annonce et garde les dernières relevées.
hl.bind("SUPER + ALT + T", hl.dsp.global("caelestia:timer"))
hl.bind("SUPER + SHIFT + T", hl.dsp.global("caelestia:captureText"))
hl.bind("SUPER + SHIFT + G", hl.dsp.global("caelestia:captureGif"))
hl.unbind("SUPER + SHIFT + C")
hl.bind("SUPER + SHIFT + C", hl.dsp.global("caelestia:colourPicker"))

-- Fonds d'écran : studio intégré au shell (vidéos natives, transitions, couleurs par fond).
-- Super+Alt+W/X/C ouvrent le studio ; un second appui le referme.
for _, key in ipairs({ "SUPER + ALT + W", "SUPER + ALT + X", "SUPER + ALT + C" }) do
    hl.unbind(key)
    hl.bind(key, hl.dsp.global("caelestia:wallpapers"))
end

-- Presse-papiers : historique intégré au shell (cliphist), écouté par caelestia-clipboard.service.
for _, key in ipairs({ "SUPER + V", "SUPER + ALT + V" }) do
    hl.unbind(key)
    hl.bind(key, hl.dsp.global("caelestia:clipboard"))
end

-- Coller directement le dernier élément copié.
hl.unbind("CTRL + SHIFT + ALT + V")
hl.bind(
    "CTRL + SHIFT + ALT + V",
    hl.dsp.exec_cmd(home .. '/.local/bin/caelestia-clipboard-paste --id "$(cliphist list | head -n1 | cut -f1)"'),
    { locked = true }
)
