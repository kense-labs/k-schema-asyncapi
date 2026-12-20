import std;
import schema_asyncapi from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for ver_i in 3 {
        for dir_i in 3 {
            for has_ch in 2 {
                for has_msg in 2 {
                    var s = str("asyncapi: ");
                    s.append(if ver_i == 0 { "2.6.0\n" } else if ver_i == 1 { "3.0.0\n" } else { "1.0.0\n" });
                    if has_ch == 1 {
                        s.append("channel ev/a ");
                        s.append(if dir_i == 0 { "publish" } else if dir_i == 1 { "subscribe" } else { "emit" });
                        if has_msg == 1 { s.append(" Payload"); }
                    }
                    let expected = ver_i < 2 && has_ch == 1 && dir_i < 2 && has_msg == 1;
                    var doc = schema_asyncapi::AsyncApiDoc { .. };
                    let rc = schema_asyncapi::read_channels(s[..], doc);
                    let actual = rc == 0;
                    let post = if expected { doc.count == 1 && doc.channels[0].message[..] == "Payload" } else { doc.count == 0 && rc != 0 };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
}
