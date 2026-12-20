import std;
import math;
import inference_openvino from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let ins = [0, 1, 2, 8];
    for ii in 0..4 {
        let ind = ins[ii];
        for rel in 0..2 {
            let n = if ind < 1 { 1 } else { ind };
            var x: f64[>..] = [];
            var w: f64[>..] = [];
            let b = [0.0];
            for k in 0..n { x.push(-1.0); w.push(1.0); }
            let res = inference_openvino::execute(x[..], w[..], b[..], ind, 1, rel == 1);
            let expected = ind >= 1 && ind <= 8;
            let post = if expected {
                res.rc == 0 && res.flops == 2 * ind && (rel == 1 && abs(res.y[0]) < 1.0e-12 || rel == 0 && abs(res.y[0] + (ind * 1.0)) < 1.0e-12)
            } else {
                res.rc == 1
            };
            law(idx, expected, res.ok, post);
            idx += 1;
        }
    }
}
