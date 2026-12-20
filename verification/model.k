import std;
import transfer_scp from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let hdrs = ["C0644 0 empty", "C0644 10 ok.bin", "C0644 10 /etc/x", "C0644 10 ..", "C0888 10 a"];
    let sizes = [0, 10, 10, 10, 10];
    let lens = [0, 9, 10, 11];
    for hi in 5 {
        for li in 4 {
            var name = str("keep");
            let r = transfer_scp::copy_remote(hdrs[hi], lens[li], name);
            let exp = hi < 2 && lens[li] == sizes[hi];
            let post = if exp {
                r.rc == 0 && r.completed && r.size == lens[li] && name[..] != "keep"
            } else {
                r.rc != 0 && !r.completed && name[..] == "keep"
            };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
