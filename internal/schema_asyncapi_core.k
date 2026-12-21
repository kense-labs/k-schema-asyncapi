namespace schema_asyncapi_core;

import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
inline fn valid_asyncapi_ver(v: const u8[:]) -> bool {
    return starts_with(v, "2.") || starts_with(v, "3.");
}
