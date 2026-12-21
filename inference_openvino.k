namespace inference_openvino;

import std;
import .internal.inference_openvino_core;

struct OvOutput {
    ok:      bool   = false,
    rc:      i64    = 0,
    out_dim: i64    = 0,
    flops:   i64    = 0,
    y:       f64[8] = [0.0; 8],
}

inline fn openvino_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid layer dimensions (1..8)"; }
    return "tensor buffer length mismatch";
}

inline fn execute(x: const f64[:], w: const f64[:], b: const f64[:], in_dim: i64, out_dim: i64, use_relu: bool) -> OvOutput {
    if in_dim < 1 || out_dim < 1 || in_dim > 8 || out_dim > 8 {
        return OvOutput { ok: false, rc: 1, .. };
    }
    if x.len != in_dim || w.len != out_dim * in_dim || b.len != out_dim {
        return OvOutput { ok: false, rc: 2, .. };
    }
    var lw: f64[64] = [0.0; 64];
    for idx in 0..w.len { lw[idx & 63] = w[idx]; }
    var out = OvOutput { ok: true, rc: 0, out_dim: out_dim, flops: 2 * in_dim * out_dim, .. };
    for o in 0..out_dim {
        let oi = o * in_dim;
        var acc = b[o];
        for i in 0..in_dim { acc += lw[(oi + i) & 63] * x[i]; }
        out.y[o] = if use_relu { inference_openvino_core::relu(acc) } else { acc };
    }
    return out;
}
