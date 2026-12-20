import std;
import archive_bz2 from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for lvl_ok in 2 {
        for rep in 0..4 {
            for budget in 4..8 {
                var buf: u8[15] = [66, 90, 104, if lvl_ok == 1 { 57 } else { 48 }, 0x31, 0x41, 0x59, 0x26, 0x53, 0x59, 65, 65, 65, 65, rep as! u8];
                let want_len = 4 + rep;
                let expected = lvl_ok == 1 && want_len <= budget;
                var out = archive_bz2::Bz2Out { .. };
                let rc = archive_bz2::expand_blocks(buf, budget, out);
                let actual = rc == 0;
                let post = if expected {
                    out.bytes_written == want_len && out.level == 9
                } else {
                    out.bytes_written == 0 && rc != 0
                };
                law(idx, expected, actual, post);
                idx += 1;
            }
        }
    }
}
