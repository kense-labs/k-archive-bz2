namespace archive_bz2_core;

import std;

inline fn check_bz2_header(buf: const u8[:]) -> i64 {
    if buf.len < 10 {
        return -1;
    }
    if buf[0] != 66 || buf[1] != 90 || buf[2] != 104 {
        return -1;
    }
    let lvl = buf[3] as i64 - 48;
    if lvl < 1 || lvl > 9 {
        return -1;
    }
    // Block magic: 0x31 0x41 0x59 0x26 0x53 0x59 ("1AY&SY")
    if buf[4] != 0x31 || buf[5] != 0x41 || buf[6] != 0x59 || buf[7] != 0x26 || buf[8] != 0x53 || buf[9] != 0x59 {
        return -2;
    }
    return lvl;
}
