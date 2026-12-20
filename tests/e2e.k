import std;
import math;
import inference_openvino from "..";

fn main() {
    let x = [1.0, -2.0];
    let w = [3.0, 1.0, -1.0, 2.0];
    let b = [0.0, 0.0];
    let r = inference_openvino::execute(x[..], w[..], b[..], 2, 2, true);
    assert(r.ok && r.flops == 8 && abs(r.y[0] - 1.0) < 1.0e-12 && abs(r.y[1]) < 1.0e-12);

    let bad = inference_openvino::execute(x[..], w[..], b[..], 0, 2, true);
    assert(!bad.ok && bad.rc == 1);
    assert(inference_openvino::openvino_diagnostic(bad.rc) == "invalid layer dimensions (1..8)");

    let b2 = inference_openvino::execute(x[..], w[..], b[..], 2, 3, false);
    assert(!b2.ok && b2.rc == 2);
    assert(inference_openvino::openvino_diagnostic(0) == "ok");
    assert(inference_openvino::openvino_diagnostic(2) == "tensor buffer length mismatch");
    print("E2E OK");
}
