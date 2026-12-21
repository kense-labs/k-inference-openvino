namespace inference_openvino_core;

import std;

inline fn relu(x: f64) -> f64 { return if x > 0.0 { x } else { 0.0 }; }
