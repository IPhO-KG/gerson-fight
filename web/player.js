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
    if (event.code === 'KeyF' && !event.repeat && !event.ctrlKey && !event.metaKey && !event.altKey && !fullscreen.hidden) {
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
    window.Module = {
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
