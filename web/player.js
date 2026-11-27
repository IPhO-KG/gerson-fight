const canvas = document.querySelector('#canvas');
const cover = document.querySelector('#cover');
const play = document.querySelector('#play');
const status = document.querySelector('#status');
const fullscreen = document.querySelector('#fullscreen');

function showError() {
    cover.hidden = false;
    status.textContent = 'The game could not start. Reload this page to try again.';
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

fullscreen.addEventListener('click', async () => {
    try {
        await canvas.requestFullscreen();
        canvas.focus();
    } catch {
        canvas.focus();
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
        printErr: console.error.bind(console),
        setStatus(message) {
            if (message) status.textContent = message;
        },
        onRuntimeInitialized() {
            cover.hidden = true;
            canvas.style.visibility = 'visible';
            canvas.focus({preventScroll: true});
            fullscreen.hidden = !canvas.requestFullscreen;
        },
        onAbort: showError,
    };

    try {
        await addScript('game.js');
        await addScript('love.js');
        await window.Love(window.Module);
    } catch (error) {
        console.error(error);
        showError();
    }
}, {once: true});
