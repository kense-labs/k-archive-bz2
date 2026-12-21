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
    if rc == 5 { return "unsafe_path"; }
    return "truncated_rle_stream";
}

inline fn is_bz2(src: const u8[:]) -> bool {
    return src.len >= 4 && src[0] == 66 && src[1] == 90 && src[2] == 104 && src[3] >= 49 && src[3] <= 57;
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
    var buf:      u8[255] = [0; 255];
    var out_len:  i64     = 0;
    var p:        i64     = 10;
    var run_char: u8      = 0;
    var run_cnt:  i64     = 0;
    let cap = if max_out < 255 { max_out } else { 255 };
    while p < src.len {
        let b = src[p];
        p += 1;
        if out_len + 1 > cap {
            return 3;
        }
        buf[out_len] = b;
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
            if out_len + rep > cap {
                return 3;
            }
            for j in rep {
                buf[out_len + j] = run_char;
            }
            out_len += rep;
            run_cnt = 0;
        }
    }
    out = Bz2Out { level: lvl, bytes_written: out_len, data: buf[0..out_len] };
    return 0;
}

fn expand_blocks_named(name: const u8[:], src: const u8[:], max_out: i64, out: Bz2Out&) -> i64 {
    out = Bz2Out { .. };
    if name.len == 0 { return 5; }
    var seg = 0;
    for i in name.len {
        let c = name[i];
        if c == 0 || c == 92 || c == 58 { return 5; }
        if c == 47 {
            if seg == 0 || (seg == 1 && name[i - 1] == 46) || (seg == 2 && name[i - 2] == 46 && name[i - 1] == 46) { return 5; }
            seg = 0;
        } else { seg += 1; }
    }
    if seg == 0 || (seg == 1 && name[name.len - 1] == 46) || (seg == 2 && name[name.len - 2] == 46 && name[name.len - 1] == 46) { return 5; }
    return expand_blocks(src, max_out, out);
}

fn compress_blocks(data: const u8[:], level: i64, out: u8[>..]&) -> i64 {
    out.clear();
    if level < 1 || level > 9 { return 1; }
    out.push(66); out.push(90); out.push(104); out.push((48 + level) as! u8);
    out.push(0x31); out.push(0x41); out.push(0x59); out.push(0x26); out.push(0x53); out.push(0x59);
    var p: i64 = 0;
    while p < data.len {
        let b = data[p];
        var run: i64 = 1;
        while p + run < data.len && data[p + run] == b && run < 259 {
            run += 1;
        }
        if run >= 4 {
            out.push(b); out.push(b); out.push(b); out.push(b);
            out.push((run - 4) as! u8);
            p += run;
        } else {
            for j in run { out.push(b); }
            p += run;
        }
    }
    return 0;
}
