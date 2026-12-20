import std;
import transfer_scp from "..";

fn main() {
    // 01: valid C0644 header matching payload length
    var name: u8[>..] = [];
    let r1 = transfer_scp::copy_remote("C0644 128 report.txt", 128, name);
    assert(r1.ok && r1.completed && r1.mode == 420 && r1.size == 128 && name[..] == "report.txt");

    // 02: diagnostics for CVE-2019-6111 path injection, size mismatch, bad octal
    var keep = str("keep");
    let e1 = transfer_scp::copy_remote("C0644 10 ../evil", 10, keep);
    assert(!e1.ok && e1.rc == 2 && transfer_scp::scp_diagnostic(e1.rc) == "unsafe_scp_target_filename" && keep[..] == "keep");
    let e2 = transfer_scp::copy_remote("C0644 10 a.txt", 9, keep);
    assert(!e2.ok && !e2.completed && e2.rc == 3 && transfer_scp::scp_diagnostic(e2.rc) == "payload_size_mismatch");
    let e3 = transfer_scp::copy_remote("C0999 10 a.txt", 10, keep);
    assert(!e3.ok && e3.rc == 1 && transfer_scp::scp_diagnostic(e3.rc) == "malformed_scp_header");

    // 03: zero-byte file copy
    let r0 = transfer_scp::copy_remote("C0600 0 empty", 0, name);
    assert(r0.ok && r0.completed && name[..] == "empty");
    print("E2E OK");
}
