.pragma library

// Adaptive label color over glass, from the WCAG relative luminance of what the glass shows.

// Grabs in flight across every surface: the frame a grab causes must not schedule another grab.
let inFlight = 0
function begin() { ++inFlight }
function end() { inFlight = Math.max(0, inFlight - 1) }
function busy() { return inFlight > 0 }

function linear(c) {
    const v = c / 255
    return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4)
}

// Mean luminance of the opaque pixels of an RGBA byte array; -1 when no pixel is opaque.
function luminance(data) {
    let sum = 0, n = 0
    for (let i = 0; i + 3 < data.length; i += 4) {
        if (data[i + 3] < 230)
            continue
        sum += 0.2126 * linear(data[i]) + 0.7152 * linear(data[i + 1]) + 0.0722 * linear(data[i + 2])
        ++n
    }
    return n > 0 ? sum / n : -1
}

// Dark labels give more contrast above 0.179; the band around it keeps the choice from flickering.
function darkLabels(lum, wasDark) {
    const band = 0.03
    return wasDark ? lum > 0.179 - band : lum > 0.179 + band
}
