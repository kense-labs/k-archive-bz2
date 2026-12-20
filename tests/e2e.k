import std;
import archive_bz2 from "..";

fn main() {
    var out = archive_bz2::Bz2Out { .. };
    // BZh9 + block magic + "AAAA" + extra 3 -> 7 'A's
    let good: u8[15] = [66, 90, 104, 57, 0x31, 0x41, 0x59, 0x26, 0x53, 0x59, 65, 65, 65, 65, 3];
    assert(archive_bz2::expand_blocks(good, 32, out) == 0);
    assert(out.level == 9 && out.bytes_written == 7 && out.data[..] == "AAAAAAA");

    // Budget exceeded rejected cleanly
    let rc_b = archive_bz2::expand_blocks(good, 5, out);
    assert(rc_b == 3 && archive_bz2::bz2_diagnostic(rc_b) == "budget_exceeded" && out.bytes_written == 0);

    // Bad block magic rejected
    let bad_m: u8[11] = [66, 90, 104, 57, 0, 0, 0, 0, 0, 0, 65];
    assert(archive_bz2::expand_blocks(bad_m, 32, out) == 2);

    // Header errors, single-byte budget, truncated RLE, >255 cap & diagnostic
    assert(archive_bz2::expand_blocks("short", 32, out) == 1);
    let bad_h: u8[10] = [88, 89, 90, 57, 0x31, 0x41, 0x59, 0x26, 0x53, 0x59];
    assert(archive_bz2::expand_blocks(bad_h, 32, out) == 1);
    let bad_lvl: u8[10] = [66, 90, 104, 48, 0x31, 0x41, 0x59, 0x26, 0x53, 0x59];
    assert(archive_bz2::expand_blocks(bad_lvl, 32, out) == 1);
    assert(archive_bz2::expand_blocks(good, 0, out) == 3);
    let trunc_rle: u8[14] = [66, 90, 104, 57, 0x31, 0x41, 0x59, 0x26, 0x53, 0x59, 65, 65, 65, 65];
    assert(archive_bz2::expand_blocks(trunc_rle, 32, out) == 4);
    let over255: u8[15] = [66, 90, 104, 57, 0x31, 0x41, 0x59, 0x26, 0x53, 0x59, 65, 65, 65, 65, 255];
    assert(archive_bz2::expand_blocks(over255, 300, out) == 3);
    assert(archive_bz2::bz2_diagnostic(4) == "truncated_rle_stream");
    print("E2E OK");
}
