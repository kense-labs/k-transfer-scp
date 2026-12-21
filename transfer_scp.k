namespace transfer_scp;
import std;
import .internal.transfer_scp_core;

struct ScpResult {
    ok:        bool = false,
    rc:        i64  = 0,
    mode:      i64  = 0,
    size:      i64  = 0,
    completed: bool = false,
}

inline fn scp_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_scp_header"; }
    if rc == 2 { return "unsafe_scp_target_filename"; }
    if rc == 3 { return "payload_size_mismatch"; }
    return "unknown_scp_error";
}

// Header: "C0644 1024 file.txt"
inline fn copy_remote(header: const u8[:], payload_len: i64, name_out: u8[>..]&) -> ScpResult {
    if header.len < 9 || header[0] != 67 || header[5] != 32 {
        return ScpResult { ok: false, rc: 1, .. };
    }
    let mode = transfer_scp_core::parse_octal4(header[1..5]);
    if mode < 0 {
        return ScpResult { ok: false, rc: 1, .. };
    }
    var sp2: i64 = -1;
    for i in 6..header.len {
        if header[i] == 32 { sp2 = i; break; }
    }
    if sp2 <= 6 || sp2 + 1 >= header.len {
        return ScpResult { ok: false, rc: 1, .. };
    }
    let size = transfer_scp_core::parse_dec(header[6..sp2]);
    if size < 0 {
        return ScpResult { ok: false, rc: 1, .. };
    }
    let fname = header[sp2 + 1..];
    if !transfer_scp_core::safe_basename(fname) {
        return ScpResult { ok: false, rc: 2, .. };
    }
    if size != payload_len {
        return ScpResult { ok: false, rc: 3, mode: mode, size: size, completed: false };
    }
    name_out.clear();
    name_out.append(fname);
    return ScpResult { ok: true, rc: 0, mode: mode, size: size, completed: true };
}
