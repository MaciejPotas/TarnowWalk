"use strict";
// Uses the included software-renderer samples. All 180-frame data below
// are synthetic, exclusively for exercising validation branches.
const compare = require("./timing_pair.cjs");
const base = require("../../docs/photorealism/BENCH-64w.json");
const stable = require("../../docs/photorealism/BENCH-64w-F8.json");
function check(value) { if (!value) throw new Error("Timing pair test failed"); }
let rejected = 0;
function reject(a, b, field) {
    try { compare(a,b); } catch (e) {
        if (!e.message.includes(field)) throw e;
        rejected++;
        return;
    }
    throw new Error("Accepted invalid " + field);
}
const pair = compare(stable, base);
check(pair.short && pair.filtersChanged && pair.frames_per_run === 12);
check(pair.rows[0].p50_ms === 2545.242 && pair.rows[1].p95_ms === 3132.092);
check(Math.abs(pair.p95_delta_ms + 632.594) < .001);
check(JSON.stringify(compare(base,stable)) === JSON.stringify(pair));
for (const [field, value] of Object.entries({
    adapter: "Other", renderer: "mobile", engine: "unknown", version: "older",
    captured_pixels: [1920,1080], start_position: "(1,2,3)", end_position: "(4,5,6)",
    short: false, scale: .75, os: "Other", driver: "Other", msaa: 2,
    mip_bias: 0, distance: 1.1, p95_ms: 2, over_50ms: 1,
    frame_ms: stable.frame_ms.slice(1), static_peak_bytes: -1
})) reject(base, {...stable, [field]:value}, field);
reject(stable, stable, "F8");
reject(base, {...stable, grounded: false}, "trasa");
reject(base, {...stable, taa: true}, "OpenGL AA");
reject(base, {...stable, frame_ms: stable.frame_ms.map((n,i) => i ? n : NaN)}, "frame_ms");
const mock = {...base, short:false, distance:6, renderer:"forward_plus", adapter:"synthetic",
    frame_ms:Array(180).fill(17), mean_ms:17, p50_ms:17, p95_ms:17, p99_ms:17,
    max_ms:17, over_33ms:0, over_50ms:0};
const filtered = {...mock, stability:true, mip_bias:.45, taa:true, screen_aa:0};
check(compare(mock,filtered).frames_per_run === 180);
reject(mock,{...filtered,taa:false},"Forward+ TAA");
const mobile = {...mock, renderer:"mobile"};
check(compare(mobile,{...mobile, stability:true, screen_aa:1, mip_bias:.45}).filtersChanged);
reject(mobile,{...mobile, stability:true, screen_aa:0, mip_bias:.45},"Mobile FXAA");
console.log("Timing comparison validated, including " + rejected + " incorrect pairs.");
