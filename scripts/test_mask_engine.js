#!/usr/bin/env node
// Small deterministic test for the browser-side visual mask signature engine.
const assert = require('node:assert/strict');
const path = require('node:path');

let frame = null;
global.document = {
  createElement() {
    return {
      width: 0,
      height: 0,
      getContext() {
        return {
          drawImage(video) { frame = video.frame; },
          getImageData() { return { data: frame }; },
        };
      },
    };
  },
};

require(path.join(__dirname, '..', 'extension', 'mask-engine.js'));
const engine = global.WB_MASK_ENGINE;
assert.ok(engine, 'mask engine must register its API');

function makeFrame(hues) {
  const data = new Uint8ClampedArray(30 * 18 * 4);
  for (let y = 0; y < 18; y++) for (let x = 0; x < 30; x++) {
    const zone = (y < 9 ? 0 : 3) + (x < 10 ? 0 : x < 20 ? 1 : 2);
    const hue = hues[zone] * Math.PI / 180;
    const i = (y * 30 + x) * 4;
    data[i] = Math.round(127 + 127 * Math.cos(hue));
    data[i + 1] = Math.round(127 + 127 * Math.cos(hue - 2.094));
    data[i + 2] = Math.round(127 + 127 * Math.cos(hue + 2.094));
    data[i + 3] = 255;
  }
  return data;
}
const video = pixels => ({ readyState: 2, videoWidth: 640, frame: pixels });
const sample = engine.capture(video(makeFrame([0, 60, 120, 180, 240, 300])));
const same = engine.capture(video(makeFrame([0, 60, 120, 180, 240, 300])));
const gray = new Uint8ClampedArray(30 * 18 * 4);
for (let i = 0; i < gray.length; i += 4) {
  gray[i] = gray[i + 1] = gray[i + 2] = 128;
  gray[i + 3] = 255;
}
const graySignature = engine.capture(video(gray));
const zeroReference = Array(54).fill(0);
assert.equal(sample.length, 54, 'signature must contain six zones and nine bins');
assert.ok(Math.abs(engine.similarity(sample, same) - 1) < 1e-9, 'same pattern must score 1');
assert.equal(graySignature.length, 54, 'achromatic frame must produce a valid signature');
assert.equal(engine.similarity(sample, zeroReference), 0, 'zero-overlap reference must score 0');
assert.equal(engine.capture({ readyState: 0, videoWidth: 0 }), null, 'unready video must not produce a mask');
console.log('Visual mask engine tests passed.');
