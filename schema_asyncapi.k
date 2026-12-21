namespace schema_asyncapi;

import std;
import .internal.schema_asyncapi_core;

struct ChannelDef {
    name:      u8[..47] = "",
    direction: u8[..15] = "",
    message:   u8[..31] = "",
}

struct AsyncApiDoc {
    version:  u8[..15]       = "",
    channels: ChannelDef[16] = [ChannelDef { .. }; 16],
    count:    i64            = 0,
}

fn asyncapi_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unsupported_asyncapi_version"; }
    if rc == 2 { return "invalid_channel_syntax"; }
    if rc == 3 { return "invalid_direction"; }
    return "no_channels_defined";
}

fn read_channels(spec: const u8[:], out: AsyncApiDoc&) -> i64 {
    var next = AsyncApiDoc { .. };
    for raw in split(spec, '\n') {
        let line = trim(raw);
        if line.len == 0 || line[0] == 35 {
            continue;
        }
        if starts_with(line, "asyncapi:") {
            let v = trim(schema_asyncapi_core::_k_sub(line, 9, line.len));
            if !schema_asyncapi_core::valid_asyncapi_ver(v) || v.len > 15 {
                return 1;
            }
            next.version = v;
        } else if starts_with(line, "channel ") {
            // Syntax: "channel user/signedup publish UserSignedUp"
            let rest = trim(schema_asyncapi_core::_k_sub(line, 8, line.len));
            let cname, r1, ok1 = split_once(rest, ' ');
            if !ok1 || cname.len == 0 || cname.len > 47 { return 2; }
            let dir, msg_raw, ok2 = split_once(trim(r1), ' ');
            let msg = trim(msg_raw);
            if !ok2 || msg.len == 0 || msg.len > 31 { return 2; }
            if dir != "publish" && dir != "subscribe" {
                return 3;
            }
            if next.count >= 16 { return 2; }
            next.channels[(next.count) & 15] = ChannelDef { name: cname, direction: dir, message: msg };
            next.count += 1;
        } else {
            return 2;
        }
    }
    if next.version.len == 0 {
        return 1;
    }
    if next.count == 0 {
        return 4;
    }
    out = next;
    return 0;
}
