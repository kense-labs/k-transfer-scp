namespace transfer_scp_core;
import std;

inline fn parse_octal4(s: const u8[:]) -> i64 {
    if s.len != 4 { return -1; }
    var v: i64 = 0;
    for i in 4 {
        let c = s[i];
        if c < 48 || c > 55 { return -1; }
        v = v * 8 + (c - 48) as i64;
    }
    return v;
}

inline fn parse_dec(s: const u8[:]) -> i64 {
    if s.len == 0 { return -1; }
    var v: i64 = 0;
    for i in s.len {
        let c = s[i];
        if c < 48 || c > 57 { return -1; }
        v = v * 10 + (c - 48) as i64;
        if v > 1000000000 { return -1; }
    }
    return v;
}

// Strict basename check (blocks '/', '\', "..", ".", empty, NUL/CRLF)
inline fn safe_basename(name: const u8[:]) -> bool {
    if name.len == 0 || name.len > 64 { return false; }
    if name == "." || name == ".." { return false; }
    for i in name.len {
        let c = name[i];
        if c == 47 || c == 92 || c == 0 || c == 10 || c == 13 { return false; }
    }
    return true;
}
