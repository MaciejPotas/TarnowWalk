"use strict";
// Run on two benchmark.json files, in either order. No dependencies.
// This checks frame timing only. It cannot detect texture shimmer.
function compareTiming(first, second) {
    const requireThat = (ok, field) => {
        if (!ok) throw new Error("Niezgodne lub niepełne dane - " + field);
    };
    requireThat(first && second, "dwie próby");
    const [normal, filtered] = first.stability ? [second, first] : [first, second];
    requireThat(normal.stability === false && filtered.stability === true, "F8");
    for (const key of ["version", "engine", "os", "adapter", "renderer", "driver",
                       "window_pixels", "viewport_pixels", "captured_pixels", "scale",
                       "msaa", "short", "start_position", "end_position"]) {
        requireThat(normal[key] != null && normal[key] !== "" &&
                    JSON.stringify(normal[key]) === JSON.stringify(filtered[key]), key);
    }
    const size = normal.captured_pixels;
    requireThat(Array.isArray(size) && size.length === 2 &&
                size.every(n => Number.isInteger(n) && n > 0), "captured_pixels");
    requireThat(typeof normal.short === "boolean", "short");
    const count = normal.short ? 12 : 180;
    const rows = [normal, filtered].map(run => {
        requireThat(run.grounded === true && Number.isFinite(run.distance) &&
                    run.distance > (run.short ? 0.1 : 2), "trasa");
        requireThat(Number.isFinite(run.mip_bias) && typeof run.taa === "boolean" &&
                    Number.isInteger(run.screen_aa), "filtrowanie");
        const raw = run.frame_ms;
        requireThat(Array.isArray(raw) && raw.length === count &&
                    raw.every(n => Number.isFinite(n) && n > 0), "frame_ms");
        const times = raw.slice().sort((a, b) => a - b);
        const percentile = fraction => times[Math.ceil(count * fraction) - 1];
        const stats = {
            p50_ms: (times[count / 2 - 1] + times[count / 2]) * 0.5,
            p95_ms: percentile(0.95),
            p99_ms: percentile(0.99),
            max_ms: times[count - 1],
            mean_ms: times.reduce((a, b) => a + b, 0) / count,
            over_33ms: times.filter(t => t > 1000 / 30).length,
            over_50ms: times.filter(t => t > 50).length
        };
        for (const [field, n] of Object.entries(stats)) {
            requireThat(Number.isFinite(run[field]) && Math.abs(run[field] - n) < 0.001, field);
        }
        for (const field of ["render_peak_bytes", "static_peak_bytes"]) {
            requireThat(Number.isSafeInteger(run[field]) && run[field] >= 0, field);
        }
        return {stability: run.stability, taa: run.taa, screen_aa: run.screen_aa,
                mip_bias: run.mip_bias, ...stats, render_peak_bytes: run.render_peak_bytes,
                static_peak_bytes: run.static_peak_bytes};
    });
    requireThat(Math.abs(normal.distance - filtered.distance) < 0.001, "distance");
    requireThat(Math.abs(filtered.mip_bias - Math.max(0.45, normal.mip_bias)) < 0.0001, "mip_bias");
    if (normal.renderer === "forward_plus") {
        requireThat(filtered.taa && filtered.screen_aa === 0, "Forward+ TAA");
    } else if (normal.renderer === "gl_compatibility") {
        requireThat(normal.taa === filtered.taa && normal.screen_aa === filtered.screen_aa, "OpenGL AA");
    } else if (normal.renderer === "mobile") {
        requireThat(filtered.screen_aa === 1, "Mobile FXAA");
    } else {
        throw new Error("Nieznany renderer");
    }
    const filtersChanged = normal.taa !== filtered.taa ||
        normal.screen_aa !== filtered.screen_aa || Math.abs(normal.mip_bias - filtered.mip_bias) > 0.0001;
    return {
        version: normal.version, os: normal.os, engine: normal.engine, adapter: normal.adapter,
        renderer: normal.renderer, driver: normal.driver, size, frames_per_run: count,
        short: normal.short, filtersChanged, rows,
        p95_delta_ms: rows[1].p95_ms - rows[0].p95_ms,
        note: "Pomiar czasu klatek. Migotanie i smużenie wymagają oceny obrazu w ruchu."
    };
}

module.exports = compareTiming;
if (require.main === module) {
    const fs = require("node:fs");
    try {
        if (process.argv.length !== 4) throw new Error("Podaj ścieżki do dwóch plików benchmark.json");
        const read = path => JSON.parse(fs.readFileSync(path, "utf8").replace(/^\uFEFF/, ""));
        console.log(JSON.stringify(compareTiming(read(process.argv[2]), read(process.argv[3])), null, 2));
    } catch (error) {
        console.error(error.message);
        process.exitCode = 1;
    }
}
