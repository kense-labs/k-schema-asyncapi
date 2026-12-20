import std;
import schema_asyncapi from "..";

fn main() {
    var doc = schema_asyncapi::AsyncApiDoc { .. };
    let spec = "asyncapi: 3.0.0\nchannel orders/created publish OrderEvent\nchannel billing/paid subscribe PaidEvent";
    assert(schema_asyncapi::read_channels(spec, doc) == 0);
    assert(doc.version[..] == "3.0.0" && doc.count == 2 && doc.channels[0].name[..] == "orders/created");

    let rc_d = schema_asyncapi::read_channels("asyncapi: 2.6.0\nchannel x/y broadcast Ev", doc);
    assert(rc_d == 3 && schema_asyncapi::asyncapi_diagnostic(rc_d) == "invalid_direction");

    // Comments/blank lines, unsupported/missing version, no channels & diagnostic
    assert(schema_asyncapi::read_channels("# c\n\nasyncapi: 1.0.0", doc) == 1);
    assert(schema_asyncapi::read_channels("channel a/b publish M", doc) == 1);
    let rc_nc = schema_asyncapi::read_channels("asyncapi: 3.0.0\n", doc);
    assert(rc_nc == 4 && schema_asyncapi::asyncapi_diagnostic(rc_nc) == "no_channels_defined");
    print("E2E OK");
}
