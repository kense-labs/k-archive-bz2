namespace archive_bz2;

import std;
import .internal.archive_bz2_core;

struct Bz2Out {
    level:         i64       = 0,
    bytes_written: i64       = 0,
    data:          u8[..255] = "",
}

inline fn bz2_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_stream_header"; }
    if rc == 2 { return "invalid_block_magic"; }
    if rc == 3 { return "budget_exceeded"; }
    return "truncated_rle_stream";
}

fn expand_blocks(src: const u8[:], max_out: i64, out: Bz2Out&) -> i64 {
    out = Bz2Out { .. };
    let lvl = archive_bz2_core::check_bz2_header(src);
    if lvl == -1 {
        return 1;
    }
    if lvl == -2 {
        return 2;
    }
    // Payload after 10-byte header uses BZip2 RLE1 encoding: 4 identical bytes followed by extra run count (0..255)
    var buf:      u8[>..] = [];
    var out_len:  i64     = 0;
    var p:        i64     = 10;
    var run_char: u8      = 0;
    var run_cnt:  i64     = 0;
    while p < src.len {
        let b = src[p];
        p += 1;
        if out_len + 1 > max_out || out_len + 1 > 255 {
            return 3;
        }
        buf.push(b);
        out_len += 1;
        if run_cnt > 0 && b == run_char {
            run_cnt += 1;
        } else {
            run_char = b;
            run_cnt = 1;
        }
        if run_cnt == 4 {
            if p >= src.len {
                return 4;
            }
            let rep = src[p] as i64;
            p += 1;
            if out_len + rep > max_out {
                return 3;
            }
            if out_len + rep > 255 {
                return 3;
            }
            for j in rep {
                buf.push(run_char);
            }
            out_len += rep;
            run_cnt = 0;
        }
    }
    out = Bz2Out { level: lvl, bytes_written: out_len, data: buf[..] };
    return 0;
}
