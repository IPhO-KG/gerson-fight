const canvas = document.querySelector('#canvas');
const stage = document.querySelector('#screen');
const cover = document.querySelector('#cover');
const play = document.querySelector('#play');
const help = document.querySelector('#help');
const guide = document.querySelector('#guide');
const status = document.querySelector('#status');
const fullscreen = document.querySelector('#fullscreen');
const release = new URL(document.currentScript.src).searchParams.get('v');

function versioned(source) {
    return release ? `${source}?v=${encodeURIComponent(release)}` : source;
}

function showError() {
    cover.hidden = false;
    status.textContent = 'The fight could not start. Reload the page or download the Kristal version below.';
}

function addScript(source) {
    return new Promise((resolve, reject) => {
        const script = document.createElement('script');
        script.src = source;
        script.onload = resolve;
        script.onerror = reject;
        document.head.append(script);
    });
}

// OpenAL normally creates its output after the game finishes downloading.
// Unlock that same output in the Start gesture and recover after tab/OS interruptions.
let gameAudio;
function resumeGameAudio() {
    if (gameAudio && (gameAudio.state === 'suspended' || gameAudio.state === 'interrupted')) {
        gameAudio.resume().catch(() => {});
    }
}

function getGameAudio(options) {
    if (!gameAudio || gameAudio.state === 'closed') {
        const Audio = window.AudioContext || window.webkitAudioContext;
        gameAudio = new Audio(options);
    }
    resumeGameAudio();
    return gameAudio;
}

for (const event of ['pointerdown', 'keydown', 'touchend', 'focus']) {
    window.addEventListener(event, resumeGameAudio, true);
}
document.addEventListener('visibilitychange', () => {
    if (!document.hidden) resumeGameAudio();
});

async function toggleFullscreen() {
    try {
        if (document.fullscreenElement) {
            await document.exitFullscreen();
        } else {
            await stage.requestFullscreen();
        }
    } catch (error) {
        console.warn('Fullscreen is unavailable.', error);
    }
    if (cover.hidden) canvas.focus({preventScroll: true});
}

// Браузер иногда теряет событие отпускания клавиши: окно потеряло фокус, всплыли
// «залипающие клавиши» Windows после нескольких нажатий Shift, сменился полноэкранный
// режим. Тогда игра считает клавишу зажатой (например, Shift = медленный режим).
// Поэтому в такие моменты сами «отпускаем» все клавиши, которые сейчас зажаты.
const heldKeys = new Map();
window.addEventListener('keydown', (event) => { heldKeys.set(event.code, event); }, true);
window.addEventListener('keyup', (event) => { heldKeys.delete(event.code); }, true);

function releaseAllKeys() {
    for (const pressed of heldKeys.values()) {
        const release = new KeyboardEvent('keyup', {
            key: pressed.key, code: pressed.code, location: pressed.location, bubbles: true,
        });
        // love.js читает устаревшие keyCode/which, их нельзя задать в конструкторе
        Object.defineProperty(release, 'keyCode', {get: () => pressed.keyCode});
        Object.defineProperty(release, 'which', {get: () => pressed.which});
        window.dispatchEvent(release);
    }
    heldKeys.clear();
}

window.addEventListener('blur', releaseAllKeys);
document.addEventListener('visibilitychange', () => { if (document.hidden) releaseAllKeys(); });
document.addEventListener('fullscreenchange', releaseAllKeys);

fullscreen.hidden = !document.fullscreenEnabled;
fullscreen.addEventListener('click', toggleFullscreen);
function toggleGuide(show) {
    guide.hidden = !show;
    help.setAttribute('aria-expanded', String(show));
}

help.addEventListener('click', () => toggleGuide(guide.hidden));
document.addEventListener('fullscreenchange', () => {
    fullscreen.setAttribute('aria-label', document.fullscreenElement ? 'Exit fullscreen' : 'Enter fullscreen');
});
document.addEventListener('keydown', (event) => {
    if (event.code === 'KeyF' && !event.repeat && !event.shiftKey && !event.ctrlKey && !event.metaKey && !event.altKey && !fullscreen.hidden) {
        event.preventDefault();
        toggleFullscreen();
        return;
    }
    if (cover.hidden || event.repeat || event.ctrlKey || event.metaKey || event.altKey) return;
    if (event.code === 'KeyZ' && !play.hidden) {
        event.preventDefault();
        if (document.activeElement === help) help.click();
        else play.click();
    } else if (event.code === 'KeyX' && !guide.hidden) {
        toggleGuide(false);
    }
});

canvas.addEventListener('webglcontextlost', (event) => {
    event.preventDefault();
    showError();
});

canvas.addEventListener('keydown', (event) => {
    if (event.key.startsWith('Arrow') || event.key === ' ') {
        event.preventDefault();
    }
});

play.addEventListener('click', async () => {
    play.hidden = true;
    status.textContent = 'Loading the fight…';
    try { getGameAudio(); } catch { /* OpenAL retries when the runtime starts. */ }
    window.Module = {
        createGameAudioContext: getGameAudio,
        arguments: ['./game.love'],
        INITIAL_MEMORY: 268435456,
        canvas,
        locateFile: (name, directory = '') => directory + versioned(name),
        printErr: console.error.bind(console),
        setStatus(message) {
            if (message) status.textContent = message;
        },
        onRuntimeInitialized() {
            cover.hidden = true;
            canvas.style.visibility = 'visible';
            canvas.focus({preventScroll: true});
        },
        onAbort: showError,
    };

    try {
        await addScript(versioned('game.js'));
        await addScript(versioned('love.js'));
        await window.Love(window.Module);
    } catch (error) {
        console.error(error);
        showError();
    }
}, {once: true});
