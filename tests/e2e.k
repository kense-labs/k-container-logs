import std;
import container_logs from "..";
import os;
fn main() {
    let stamp = "2026-01-01T00:00:00.001Z ";
    let data = str(stamp, "stdout P a\0\n", stamp, "stderr P b\n", stamp, "stdout F  c\n", stamp, "stderr F d\n", stamp, "stdout F \n");
    let file = str("cri-", random_seed()); assert(write_file(file, data));
    let fd = os_reader::open(file); assert(fd > 0); var buffer = str(""); var a = str(""); var b = str(""); var value = str("keep");
    var s = container_logs::Streams { .. }; var result = container_logs::Line { .. }; var n = 0;
    while os_reader::read(fd, buffer, 3) > 0 {
        let rc = container_logs::demux_logs(buffer, 16, s, a, b, result, value); if rc == 1 { continue; }
        assert(rc == 0 && result.stderr == (n % 2 == 1) && result.nanos == 1000000);
        if n < 2 { assert(!result.complete && value[..] == "keep" && container_logs::finish(s, "") == 5); }
        if n == 2 { assert(result.complete && value[..] == "a\0 c" && b[..] == "b"); }
        if n == 3 { assert(value[..] == "bd" && b.len == 0); }
        if n == 4 { assert(value.len == 0 && result.complete); }
        let tail = str(buffer[result.used..]); buffer.clear(); buffer.append(tail); n += 1;
    }
    os_reader::close(fd); assert(delete_file(file) && n == 5 && container_logs::finish(s, buffer) == 0);
    assert(container_logs::demux_logs(str(stamp, "stderr P \n"), 0, s, a, b, result, value) == 0 && container_logs::finish(s, "") == 5);
    var tz_a = str(""); var tz_b = str(""); var tz_v = str(""); var tz_s = container_logs::Streams { .. }; var tz_r = container_logs::Line { .. };
    assert(container_logs::demux_logs("2026-01-01T08:00:00.001+08:00 stdout F ok\n", 16, tz_s, tz_a, tz_b, tz_r, tz_v) == 0 && tz_v[..] == "ok");
    assert(container_logs::demux_logs("2026-01-01T00:00:00.001-05:30 stdout F ok2\n", 16, tz_s, tz_a, tz_b, tz_r, tz_v) == 0 && tz_v[..] == "ok2");
    assert(container_logs::logs_diagnostic(4) == "log size limit"); print("E2E OK");
}
