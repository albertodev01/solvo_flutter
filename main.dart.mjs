// Compiles a dart2wasm-generated main module from `source` which can then
// be instantiated via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(
      await _compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm module from `bytes` which is then
// instantiable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

let _isCompileStreamingSupported;
async function _compileStreaming(source, builtins) {
  _isCompileStreamingSupported ??= WebAssembly.compileStreaming(
    new Response(
      new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,2,23,1,14,119,97,115,109,58,106,115,45,115,116,114,105,110,103,4,99,97,115,116,0,0]),
      {headers: {'Content-Type': 'application/wasm'}},
    ),
    builtins,
  ).then(() => false, (e) => e instanceof WebAssembly.CompileError);
  if (await _isCompileStreamingSupported) {
    return WebAssembly.compileStreaming(source, builtins);
  }
  return WebAssembly.compile(await (await source).arrayBuffer(), builtins);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arguments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `use-load-ids` option is passed. Each load ID maps to
  //   one or more wasm files as specified in the emitted JSON file. It also
  //   takes a callback that should be invoked for each loaded module with 2
  //   arguments: (1) the module name, (2) the loaded module in a format
  //   supported by `WebAssembly.compile` or `WebAssembly.compileStreaming`.
  //   The callback returns a Promise that resolves when the module is
  //   instantiated.
  //   loadDeferredId should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports, {loadDeferredModules, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            AB: (decoder, codeUnits) => decoder.decode(codeUnits),
      AC: Function.prototype.call.bind(DataView.prototype.getFloat64),
      AD: x0 => x0.state,
      AE: x0 => x0.screen,
      AF: (x0,x1) => x0.replaceWith(x1),
      AG: x0 => x0.languages,
      AH: x0 => x0.innerHeight,
      AI: a => a.pop(),
      AJ: x0 => x0.rasterEndMilliseconds,
      B: s => printToConsole(s),
      BB: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      BC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      BD: (x0,x1,x2) => x0.addEventListener(x1,x2),
      BE: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      BF: (x0,x1) => { x0.className = x1 },
      BG: (x0,x1) => x0.observe(x1),
      BH: x0 => x0.height,
      BI: x0 => new WeakRef(x0),
      BJ: x0 => x0.rasterStartMilliseconds,
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: () => new TextDecoder("utf-8", {fatal: true}),
      CC: (t, s) => t.set(s),
      CD: (x0,x1) => x0.go(x1),
      CE: (x0,x1) => x0.removeProperty(x1),
      CF: (x0,x1) => { x0.tabIndex = x1 },
      CG: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      CH: x0 => x0.width,
      CI: x0 => x0.deref(),
      CJ: x0 => x0.imageBitmaps,
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: () => new TextDecoder("utf-8", {fatal: false}),
      DC: Function.prototype.call.bind(DataView.prototype.setFloat32),
      DD: (x0,x1) => x0.append(x1),
      DE: (x0,x1) => x0.appendChild(x1),
      DF: (x0,x1) => { x0.action = x1 },
      DG: x0 => new ResizeObserver(x0),
      DH: x0 => x0.clientHeight,
      DI: () => globalThis.WeakRef,
      DJ: x0 => x0.canvasKitMaximumSurfaces,
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: s => s.toUpperCase(),
      EC: Function.prototype.call.bind(DataView.prototype.getFloat32),
      ED: (x0,x1) => { x0.textContent = x1 },
      EE: x0 => x0.debugShowSemanticsNodes,
      EF: (x0,x1) => { x0.method = x1 },
      EG: x0 => globalThis.parseFloat(x0),
      EH: x0 => x0.clientWidth,
      EI: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      EJ: x0 => x0.hostElement,
      F: () => new Error().stack,
      FB: Object.is,
      FC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      FD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      FE: (o, c) => o instanceof c,
      FF: (x0,x1) => { x0.noValidate = x1 },
      FG: (x0,x1) => x0.getComputedStyle(x1),
      FH: x0 => x0.innerWidth,
      FI: (a, s, e) => a.slice(s, e),
      FJ: x0 => x0.location,
      G: s => JSON.stringify(s),
      GB: (x0,x1) => x0.test(x1),
      GC: Function.prototype.call.bind(DataView.prototype.getUint32),
      GD: x0 => x0.parentElement,
      GE: x0 => x0.vendor,
      GF: x0 => x0.isConnected,
      GG: x0 => x0.documentElement,
      GH: (x0,x1) => x0.removeChild(x1),
      GI: x0 => x0.close(),
      GJ: (x0,x1) => x0.getModifierState(x1),
      H: Function.prototype.call.bind(Number.prototype.toString),
      HB: x0 => x0.index,
      HC: Function.prototype.call.bind(DataView.prototype.setUint32),
      HD: (x0,x1) => x0.querySelectorAll(x1),
      HE: (x0,x1) => x0.createTextNode(x1),
      HF: x0 => x0.click(),
      HG: x0 => x0.computedStyleMap(),
      HH: x0 => x0.firstChild,
      HI: x0 => x0.height,
      HJ: x0 => x0.metaKey,
      I: Function.prototype.call.bind(String.prototype.indexOf),
      IB: (x0,x1) => x0[x1],
      IC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      ID: x0 => x0.length,
      IE: (x0,x1) => { x0.nonce = x1 },
      IF: (x0,x1) => x0.getElementsByClassName(x1),
      IG: (x0,x1) => x0.get(x1),
      IH: x0 => x0.viewConstraints,
      II: x0 => x0.width,
      IJ: x0 => x0.altKey,
      J: (s, p, i) => s.lastIndexOf(p, i),
      JB: x0 => x0.pop(),
      JC: Function.prototype.call.bind(DataView.prototype.getInt32),
      JD: (x0,x1) => x0.item(x1),
      JE: x0 => x0.nonce,
      JF: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      JG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      JH: x0 => x0.hostElement,
      JI: (x0,x1,x2,x3,x4,x5) => x0.createImageBitmap(x1,x2,x3,x4,x5),
      JJ: x0 => x0.ctrlKey,
      K: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      KB: x0 => x0.flags,
      KC: Function.prototype.call.bind(DataView.prototype.setInt32),
      KD: x0 => x0.userAgent,
      KE: () => globalThis.window.flutterConfiguration,
      KF: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF64ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      KG: x0 => x0.matches,
      KH: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      KI: (x0,x1) => x0.createImageBitmap(x1),
      KJ: x0 => x0.isComposing,
      L: o => o === undefined,
      LB: (a, i, v) => a[i] = v,
      LC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      LD: x0 => x0.maxTouchPoints,
      LE: (x0,x1) => x0.attachShadow(x1),
      LF: (x0,x1) => x0.contains(x1),
      LG: (x0,x1) => x0.matchMedia(x1),
      LH: x0 => ({runApp: x0}),
      LI: x0 => new Blob(x0),
      LJ: x0 => x0.code,
      M: o => String(o),
      MB: (l, r) => l === r,
      MC: o => o instanceof Uint16Array,
      MD: x0 => x0.platform,
      ME: x0 => x0.preventDefault(),
      MF: (s) => +s,
      MG: x0 => x0.matches,
      MH: Function.prototype.call.bind(DataView.prototype.setBigInt64),
      MI: x0 => x0.close(),
      MJ: x0 => x0.repeat,
      N: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      NB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      NC: Function.prototype.call.bind(DataView.prototype.getUint16),
      ND: x0 => x0.navigator,
      NE: (x0,x1) => x0.contains(x1),
      NF: x0 => x0.target,
      NG: x0 => x0.timeStamp,
      NH: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      NI: x0 => x0.naturalHeight,
      NJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      O: (x0,x1) => x0.didCreateEngineInitializer(x1),
      OB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI16ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      OC: Function.prototype.call.bind(DataView.prototype.setUint16),
      OD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      OE: (x0,x1) => x0.focus(x1),
      OF: (x0,x1) => x0.dispatchEvent(x1),
      OG: (x0,x1) => x0.hasAttribute(x1),
      OH: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      OI: x0 => x0.naturalWidth,
      OJ: x0 => x0.extraAssets,
      P: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      PB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      PC: o => o instanceof Int16Array,
      PD: Date.now,
      PE: (x0,x1) => x0.closest(x1),
      PF: (x0,x1) => x0.createEvent(x1),
      PG: x0 => x0.type,
      PH: () => typeof dartUseDateNowForTicks !== "undefined",
      PI: (x0,x1) => { x0.src = x1 },
      PJ: x0 => x0.fontManifest,
      Q: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      QB: Function.prototype.call.bind(String.prototype.toLowerCase),
      QC: Function.prototype.call.bind(DataView.prototype.getInt16),
      QD: (x0,x1,x2) => x0.setAttribute(x1,x2),
      QE: (x0,x1) => x0.getAttribute(x1),
      QF: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      QG: (x0,x1) => x0.getModifierState(x1),
      QH: () => Date.now(),
      QI: x0 => x0.displayHeight,
      QJ: x0 => x0.assetManifest,
      R: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      RB: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      RC: Function.prototype.call.bind(DataView.prototype.setInt16),
      RD: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      RE: x0 => x0.activeElement,
      RF: x0 => x0.readText(),
      RG: x0 => x0.buttons,
      RH: () => 1000 * performance.now(),
      RI: x0 => x0.displayWidth,
      RJ: x0 => x0.buildConfig,
      S: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      SB: () => ({}),
      SC: o => o instanceof Uint8ClampedArray,
      SD: x0 => x0.style,
      SE: (x0,x1) => x0.add(x1),
      SF: x0 => x0.clipboard,
      SG: x0 => x0.ctrlKey,
      SH: x0 => new Uint8Array(x0),
      SI: x0 => x0.duration,
      SJ: x0 => x0.length,
      T: x0 => new Promise(x0),
      TB: (o, p, v) => o[p] = v,
      TC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      TD: (x0,x1) => x0.createElement(x1),
      TE: x0 => x0.classList,
      TF: (x0,x1) => x0.writeText(x1),
      TG: x0 => x0.getBoundingClientRect(),
      TH: (x0,x1,x2) => x0.slice(x1,x2),
      TI: (x0,x1) => ({frameIndex: x0,completeFramesOnly: x1}),
      TJ: x0 => x0.getReader(),
      U: (x0,x1,x2) => x0.call(x1,x2),
      UB: () => [],
      UC: Function.prototype.call.bind(DataView.prototype.setInt8),
      UD: x0 => x0.body,
      UE: x0 => x0.data,
      UF: x0 => x0.unlock(),
      UG: x0 => x0.y,
      UH: (x0,x1) => x0.decode(x1),
      UI: (x0,x1) => x0.decode(x1),
      UJ: x0 => x0.value,
      V: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      VB: (a, i) => a.push(i),
      VC: Function.prototype.call.bind(DataView.prototype.getInt8),
      VD: x0 => x0.remove(),
      VE: x0 => x0.scrollTop,
      VF: (x0,x1) => x0.lock(x1),
      VG: x0 => x0.x,
      VH: (x0,x1) => x0.adoptText(x1),
      VI: x0 => x0.image,
      VJ: x0 => x0.done,
      W: x0 => new Array(x0),
      WB: x0 => x0.random(),
      WC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      WD: (x0,x1) => x0.getPropertyValue(x1),
      WE: (handle) => clearTimeout(handle),
      WF: x0 => x0.orientation,
      WG: x0 => x0.top,
      WH: x0 => x0.first(),
      WI: x0 => x0.close(),
      WJ: x0 => x0.read(),
      X: o => [o],
      XB: () => globalThis.Math,
      XC: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      XD: (x0,x1) => x0.warn(x1),
      XE: (x0,x1) => x0.removeAttribute(x1),
      XF: (x0,x1) => x0.querySelector(x1),
      XG: x0 => x0.left,
      XH: x0 => x0.next(),
      XI: (x0,x1,x2,x3,x4) => ({type: x0,data: x1,premultiplyAlpha: x2,colorSpaceConversion: x3,preferAnimation: x4}),
      XJ: x0 => x0.body,
      Y: (o0, o1) => [o0, o1],
      YB: b => !!b,
      YC: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      YD: x0 => x0.console,
      YE: (x0,x1) => { x0.value = x1 },
      YF: (x0,x1) => { x0.content = x1 },
      YG: x0 => x0.offsetTop,
      YH: x0 => x0.current(),
      YI: x0 => new window.ImageDecoder(x0),
      YJ: (x0,x1) => new OffscreenCanvas(x0,x1),
      Z: (o0, o1, o2) => [o0, o1, o2],
      ZB: x0 => new Int8Array(x0),
      ZC: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      ZD: (x0,x1) => { x0.id = x1 },
      ZE: (x0,x1) => { x0.value = x1 },
      ZF: x0 => x0.head,
      ZG: x0 => x0.scrollLeft,
      ZH: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      ZI: x0 => x0.name,
      ZJ: x0 => x0.assetBase,
      a: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      aB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      aC: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      aD: s => s.trimLeft(),
      aE: x0 => x0.value,
      aF: (x0,x1) => { x0.name = x1 },
      aG: x0 => x0.offsetLeft,
      aH: x0 => x0.v8BreakIterator,
      aI: x0 => x0.repetitionCount,
      aJ: x0 => x0.loader,
      b: (x0,x1,x2) => { x0[x1] = x2 },
      bB: x0 => new Uint8Array(x0),
      bC: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      bD: (o, p, r) => o.replace(p, () => r),
      bE: x0 => x0.selectionDirection,
      bF: (x0,x1) => { x0.title = x1 },
      bG: x0 => x0.offsetParent,
      bH: () => globalThis.Intl,
      bI: x0 => x0.frameCount,
      bJ: () => globalThis._flutter,
      c: o => o,
      cB: x0 => new Uint8ClampedArray(x0),
      cC: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      cD: (o, p, r) => o.replaceAll(p, () => r),
      cE: x0 => x0.selectionStart,
      cF: () => globalThis.document,
      cG: x0 => x0.offsetY,
      cH: (x0,x1) => x0.segment(x1),
      cI: x0 => x0.selectedTrack,
      d: (o, p) => o[p],
      dB: x0 => new Int16Array(x0),
      dC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      dD: s => s.trim(),
      dE: x0 => x0.selectionEnd,
      dF: (x0,x1) => x0.vibrate(x1),
      dG: x0 => x0.offsetX,
      dH: x0 => x0.index,
      dI: x0 => x0.completed,
      e: () => globalThis,
      eB: x0 => new Uint16Array(x0),
      eC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      eD: (a, s) => a.join(s),
      eE: x0 => x0.value,
      eF: (o, p) => p in o,
      eG: x0 => x0.deltaMode,
      eH: x0 => x0.next(),
      eI: x0 => x0.ready,
      f: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      fB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI16ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      fC: x0 => x0.history,
      fD: (x0,x1) => x0.error(x1),
      fE: x0 => x0.selectionDirection,
      fF: x0 => x0.arrayBuffer(),
      fG: x0 => x0.deltaY,
      fH: x0 => x0.value,
      fI: x0 => x0.tracks,
      g: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gB: x0 => new Int32Array(x0),
      gC: () => globalThis.window,
      gD: () => globalThis.console,
      gE: x0 => x0.selectionStart,
      gF: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      gG: x0 => x0.deltaX,
      gH: x0 => x0.done,
      gI: () => globalThis.window.ImageDecoder,
      h: (x0,x1) => ({addView: x0,removeView: x1}),
      hB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      hC: x0 => x0.search,
      hD: s => s.trimRight(),
      hE: x0 => x0.selectionEnd,
      hF: x0 => x0.status,
      hG: x0 => x0.wheelDeltaY,
      hH: (o, m, a) => o[m].apply(o, a),
      hI: (o, p) => p in o,
      i: (x0,x1) => x0.exec(x1),
      iB: x0 => new Uint32Array(x0),
      iC: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      iD: (x0,x1) => x0.requestAnimationFrame(x1),
      iE: (x0,x1) => { x0.name = x1 },
      iF: (x0,x1) => x0.fetch(x1),
      iG: x0 => x0.wheelDeltaX,
      iH: x0 => x0.iterator,
      iI: x0 => x0.groups,
      j: x0 => x0.length,
      jB: x0 => new Float32Array(x0),
      jC: x0 => x0.location,
      jD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      jE: (x0,x1) => { x0.placeholder = x1 },
      jF: x0 => x0.content,
      jG: x0 => x0.bottom,
      jH: () => globalThis.Symbol,
      jI: (x0,x1,x2) => x0.insertBefore(x1,x2),
      k: o => o,
      kB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      kC: x0 => x0.pathname,
      kD: x0 => x0.now(),
      kE: (x0,x1) => { x0.autocomplete = x1 },
      kF: x0 => x0.document,
      kG: x0 => x0.right,
      kH: (x0,x1) => new Intl.Segmenter(x0,x1),
      kI: x0 => x0.id,
      l: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      lB: x0 => new Float64Array(x0),
      lC: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      lD: x0 => x0.performance,
      lE: (x0,x1) => { x0.type = x1 },
      lF: x0 => x0.language,
      lG: x0 => x0.clientY,
      lH: x0 => x0.Segmenter,
      lI: x0 => x0.offsetHeight,
      m: (x0,x1) => { x0.lastIndex = x1 },
      mB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      mC: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      mD: (x0,x1) => x0.unregister(x1),
      mE: (x0,x1) => { x0.name = x1 },
      mF: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      mG: x0 => x0.clientX,
      mH: x0 => x0.buffer,
      mI: x0 => x0.offsetWidth,
      n: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      nB: x0 => new ArrayBuffer(x0),
      nC: o => Object.keys(o),
      nD: () => globalThis.window.FinalizationRegistry,
      nE: (x0,x1) => { x0.placeholder = x1 },
      nF: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      nG: x0 => x0.changedTouches,
      nH: x0 => x0.wasmMemory,
      nI: x0 => x0.stopPropagation(),
      o: o => o instanceof RegExp,
      oB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      oC: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      oD: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      oE: (x0,x1) => { x0.scrollTop = x1 },
      oF: (x0,x1) => x0.querySelector(x1),
      oG: x0 => x0.key,
      oH: () => globalThis.window._flutter_skwasmInstance,
      oI: x0 => x0.disabled,
      p: o => o,
      pB: (x0,x1,x2) => new DataView(x0,x1,x2),
      pC: f => f.dartFunction,
      pD: x0 => new window.FinalizationRegistry(x0),
      pE: x0 => x0.tagName,
      pF: (x0,x1) => x0.querySelectorAll(x1),
      pG: x0 => x0.identifier,
      pH: () => new TextDecoder(),
      pI: (x0,x1) => { x0.min = x1 },
      q: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      qB: (o, p) => o[p],
      qC: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      qD: x0 => x0.scale,
      qE: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      qF: x0 => x0.tabIndex,
      qG: x0 => x0.touches,
      qH: (map, o, v) => map.set(o, v),
      qI: (x0,x1) => { x0.max = x1 },
      r: x0 => x0.dotAll,
      rB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      rC: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      rD: x0 => x0.visualViewport,
      rE: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      rF: x0 => x0.parentNode,
      rG: x0 => x0.pressure,
      rH: (map, o) => map.get(o),
      rI: (x0,x1) => { x0.disabled = x1 },
      s: x0 => x0.unicode,
      sB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      sC: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      sD: x0 => x0.devicePixelRatio,
      sE: x0 => x0.visibilityState,
      sF: x0 => x0.clientY,
      sG: x0 => x0.tiltY,
      sH: () => new WeakMap(),
      sI: (x0,x1) => { x0.scrollLeft = x1 },
      t: x0 => x0.ignoreCase,
      tB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      tC: (o, i) => o[i],
      tD: (d, digits) => d.toFixed(digits),
      tE: x0 => x0.hasFocus(),
      tF: x0 => x0.clientX,
      tG: x0 => x0.tiltX,
      tH: x0 => x0.debugSkipFontRetryDelay,
      tI: (x0,x1) => { x0.spellcheck = x1 },
      u: x0 => x0.multiline,
      uB: o => o.byteOffset,
      uC: o => o.length,
      uD: x0 => x0.maxHeight,
      uE: x0 => x0.relatedTarget,
      uF: x0 => x0.shiftKey,
      uG: x0 => x0.pointerType,
      uH: (x0,x1,x2) => x0.set(x1,x2),
      uI: (x0,x1) => { x0.disabled = x1 },
      v: (string, token) => string.split(token),
      vB: o => o.buffer,
      vC: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      vD: x0 => x0.maxWidth,
      vE: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      vF: x0 => x0.disconnect(),
      vG: x0 => x0.pointerId,
      vH: x0 => x0.fontFallbackBaseUrl,
      vI: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      w: o => o instanceof Array,
      wB: (b, o) => new DataView(b, o),
      wC: x0 => x0.state,
      wD: x0 => x0.minHeight,
      wE: x0 => x0.keyCode,
      wF: x0 => new Intl.Locale(x0),
      wG: x0 => x0.getCoalescedEvents(),
      wH: (handle) => clearInterval(handle),
      wI: (x0,x1) => x0.getContext(x1),
      x: (a, i) => a[i],
      xB: (b, o, l) => new DataView(b, o, l),
      xC: x0 => x0.hash,
      xD: x0 => x0.minWidth,
      xE: (x0,x1) => x0.scrollIntoView(x1),
      xF: x0 => x0.region,
      xG: x0 => x0.blur(),
      xH: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      xI: (x0,x1) => { x0.height = x1 },
      y: a => a.length,
      yB: Function.prototype.call.bind(DataView.prototype.getUint8),
      yC: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      yD: x0 => x0.height,
      yE: x0 => x0.multiViewEnabled,
      yF: x0 => x0.script,
      yG: x0 => x0.button,
      yH: () => Date.now(),
      yI: (x0,x1) => { x0.width = x1 },
      z: (string, times) => string.repeat(times),
      zB: Function.prototype.call.bind(DataView.prototype.setUint8),
      zC: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      zD: x0 => x0.width,
      zE: x0 => x0.parent,
      zF: x0 => x0.language,
      zG: (x0,x1) => x0.prepend(x1),
      zH: (a, i) => a.splice(i, 1),
      zI: (x0,x1) => x0.transferFromImageBitmap(x1),

    };

    const baseImports = {
      _: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
    });

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
