// Flutter draws above the page: without this, the loader would keep spinning
// behind the app.
window.addEventListener(
    'flutter-first-frame',
    () => document.querySelector('.loader')?.remove(),
    { once: true },
);
