namespace schema_asyncapi_core;

import std;

fn valid_asyncapi_ver(v: const u8[:]) -> bool {
    return starts_with(v, "2.") || starts_with(v, "3.");
}
