namespace container_logs;
import std;
import .internal.log_time;
struct Line { stderr: bool = false, complete: bool = false, seconds: i64 = 0, nanos: i64 = 0, used: i64 = 0 }
struct Streams { stdout_open: bool = false, stderr_open: bool = false }
inline fn logs_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "need more bytes"; } if rc == 2 { return "invalid timestamp"; }
    if rc == 3 { return "invalid stream or tag"; } if rc == 4 { return "log size limit"; } return "incomplete stream at EOF";
}
// Consume one physical CRI record. The reported timestamp is that of the
// current record. A P fragment never publishes a line or clears previous output.
fn demux_logs(wire: const u8[:], limit: i64, state: Streams&, stdout: u8[>..]&, stderr: u8[>..]&, line: Line&, out: u8[>..]&) -> i64 {
    if limit < 0 || limit > 1048576 || stdout.len > limit || stderr.len > limit { return 4; }
    let stop = find(wire[..min(wire.len, limit + 129)], "\n");
    if stop < 0 { return if wire.len > limit + 128 { 4 } else { 1 }; }
    let stamp, rest, space = split_once(wire[..stop], 32);
    if !space || stamp.len > 35 { return 2; }
    let seconds, ns, valid = log_time::parse_timestamp(stamp); if !valid { return 2; }
    let channel, tail, sep = split_once(rest, 32); let tag, body, found = split_once(tail, 32);
    if !sep || !found || (channel != "stdout" && channel != "stderr") || (tag != "P" && tag != "F") { return 3; }
    let error = channel == "stderr"; let full = tag == "F";
    let buffered = if error { stderr.len } else { stdout.len };
    if buffered + body.len > limit { return 4; }
    if full {
        out.clear(); if error { out.append(stderr); stderr.clear(); } else { out.append(stdout); stdout.clear(); }
        out.append(body);
    } else if error { stderr.append(body); } else { stdout.append(body); }
    if error { state.stderr_open = !full; } else { state.stdout_open = !full; }
    line = Line { error, full, seconds, ns, stop + 1 }; return 0;
}
inline fn finish(state: const Streams&, pending: const u8[:]) -> i64 {
    if state.stdout_open || state.stderr_open || pending.len > 0 { return 5; } return 0;
}
