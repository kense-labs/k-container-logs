import std;
import container_logs from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0; let streams = ["stdout", "stderr", "stdin"]; let tags = ["P", "F", "X"];
    for channel in 3 { for tag in 3 { for time in 2 { for capacity in 5 { for size in 4 { for newline in 2 {
        let payload = "abc"; let wire = str(if time == 1 { "1970-01-01T00:00:01.02Z" } else { "2025-02-30T00:00:00Z" }, " ", streams[channel], " ", tags[tag], " ", payload[..size], if newline == 1 { "\nnext" } else { "" });
        var left = str("L"); var right = str("RR"); var value = str("saved");
        var s = container_logs::Streams { true, true }; var line = container_logs::Line { false, false, 9, 8, 7 };
        let rc = container_logs::demux_logs(wire, capacity, s, left, right, line, value);
        let code = if capacity < 2 { 4 } else if newline == 0 { 1 } else if time == 0 { 2 } else if channel == 2 || tag == 2 { 3 } else if size + 1 + channel > capacity { 4 } else { 0 };
        var post = left[..] == "L" && right[..] == "RR" && s.stdout_open && s.stderr_open && value[..] == "saved" && line.used == 7 && line.seconds == 9;
        if code == 0 {
            let msg = str(if channel == 0 { "L" } else { "RR" }, payload[..size]);
            let active = if channel == 0 { left[..] } else { right[..] };
            post = line.seconds == 1 && line.nanos == 20000000 && line.used == wire.len - 4 && line.stderr == (channel == 1) && line.complete == (tag == 1);
            post = post && (if channel == 0 { right[..] == "RR" && s.stderr_open && s.stdout_open == (tag == 0) } else { left[..] == "L" && s.stdout_open && s.stderr_open == (tag == 0) });
            post = post && (if tag == 0 { active == msg[..] && value[..] == "saved" } else { active.len == 0 && value[..] == msg[..] });
        }
        law(k, code == 0, rc == 0, rc == code && post); k += 1;
    } } } } } }
}
