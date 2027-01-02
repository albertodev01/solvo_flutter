window.addEventListener(
    'flutter-first-frame',
    () => document.querySelector('.loader')?.remove(),
    { once: true },
);
