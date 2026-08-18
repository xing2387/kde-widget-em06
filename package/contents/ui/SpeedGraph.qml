import QtQuick 2.15

/**
 * SpeedGraph – Canvas-based real-time speed history chart.
 *
 * Properties:
 *   rxHistory  : Array  – download speed samples (bytes/s), newest last
 *   txHistory  : Array  – upload speed samples (bytes/s), newest last
 *   maxSamples : int    – how many samples the caller keeps (for X scaling)
 */
Canvas {
    id: graph

    property var rxHistory:  []
    property var txHistory:  []
    property int maxSamples: 60

    // Colors
    readonly property color rxColor: "#00d4aa"   // teal  – download
    readonly property color txColor: "#ff9500"   // amber – upload

    onRxHistoryChanged: requestPaint()
    onTxHistoryChanged: requestPaint()
    onWidthChanged:     requestPaint()
    onHeightChanged:    requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)

        var rx = rxHistory
        var tx = txHistory
        if (rx.length === 0 && tx.length === 0) {
            _drawEmpty(ctx)
            return
        }

        // ── Auto-scale: find max across both series ──────────────
        var all = rx.concat(tx)
        var maxVal = 0
        for (var i = 0; i < all.length; i++) {
            if (all[i] > maxVal) maxVal = all[i]
        }
        // Minimum scale: 10 KB/s so the graph isn't all-flat when idle
        maxVal = Math.max(maxVal, 10240)
        // Round up to a nice power-of-two multiple for the grid
        var scale = 1
        while (scale < maxVal) scale *= 2

        // ── Grid lines (3 horizontal, subtle) ───────────────────
        ctx.strokeStyle = Qt.rgba(1, 1, 1, 0.06)
        ctx.lineWidth   = 1
        for (var g = 1; g <= 3; g++) {
            var gy = height - (g / 4) * height
            ctx.beginPath()
            ctx.moveTo(0, gy)
            ctx.lineTo(width, gy)
            ctx.stroke()
        }

        // ── Draw filled area + stroke line for each series ───────
        _drawSeries(ctx, rx, scale, rxColor, 0.18)
        _drawSeries(ctx, tx, scale, txColor, 0.18)
        _drawStroke(ctx, rx, scale, rxColor)
        _drawStroke(ctx, tx, scale, txColor)
    }

    function _xOf(idx, n) {
        // Map sample index to x pixel. Newest sample is at the right edge.
        var totalSlots = Math.max(maxSamples - 1, 1)
        var startIdx   = maxSamples - n          // left-most sample's virtual index
        return (startIdx + idx) / totalSlots * width
    }

    function _yOf(val, scale) {
        var padding = 4
        return height - padding - (val / scale) * (height - padding * 2)
    }

    function _drawSeries(ctx, data, scale, color, fillAlpha) {
        var n = data.length
        if (n < 2) return

        ctx.beginPath()
        ctx.moveTo(_xOf(0, n), _yOf(data[0], scale))
        for (var i = 1; i < n; i++) {
            ctx.lineTo(_xOf(i, n), _yOf(data[i], scale))
        }
        // Close path down to baseline
        ctx.lineTo(_xOf(n - 1, n), height)
        ctx.lineTo(_xOf(0, n),     height)
        ctx.closePath()

        ctx.fillStyle   = color
        ctx.globalAlpha = fillAlpha
        ctx.fill()
        ctx.globalAlpha = 1.0
    }

    function _drawStroke(ctx, data, scale, color) {
        var n = data.length
        if (n < 2) return

        ctx.beginPath()
        ctx.moveTo(_xOf(0, n), _yOf(data[0], scale))
        for (var i = 1; i < n; i++) {
            ctx.lineTo(_xOf(i, n), _yOf(data[i], scale))
        }
        ctx.strokeStyle = color
        ctx.lineWidth   = 1.5
        ctx.globalAlpha = 0.85
        ctx.stroke()
        ctx.globalAlpha = 1.0
    }

    function _drawEmpty(ctx) {
        ctx.strokeStyle = Qt.rgba(1, 1, 1, 0.05)
        ctx.lineWidth   = 1
        ctx.setLineDash([4, 4])
        ctx.beginPath()
        ctx.moveTo(0, height / 2)
        ctx.lineTo(width, height / 2)
        ctx.stroke()
        ctx.setLineDash([])
    }
}
