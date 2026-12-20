import std;
import schema_asyncapi from "..";

fn main() {
    var doc = schema_asyncapi::AsyncApiDoc { .. };
    let spec = "asyncapi: 3.0.0\nchannel orders/created publish OrderEvent\nchannel billing/paid subscribe PaidEvent";
    assert(schema_asyncapi::read_channels(spec, doc) == 0);
    assert(doc.version[..] == "3.0.0" && doc.count == 2 && doc.channels[0].name[..] == "orders/created");

    let rc_d = schema_asyncapi::read_channels("asyncapi: 2.6.0\nchannel x/y broadcast Ev", doc);
    assert(rc_d == 3 && schema_asyncapi::asyncapi_diagnostic(rc_d) == "invalid_direction");
    print("E2E OK");
}
