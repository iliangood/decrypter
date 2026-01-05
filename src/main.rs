mod alphabets;
use std::{
    collections::HashMap,
    io::{self, Read},
};

use crate::alphabets::{RUSSIAN_FREQ, fill_space};

fn counter(str: &str, segments: usize) -> Vec<Vec<(char, f64)>> {
    let mut chars = HashMap::<(usize, char), u64>::new();
    let mut i = 0usize;
    let mut total = 0u64;
    for ch in str.chars() {
        if !ch.is_alphabetic() {
            continue;
        }
        total += 1;
        *chars.entry((i, ch)).or_insert(0) += 1;
        i += 1;
        if i == segments {
            i = 0;
        }
    }
    let total = total as f64;
    let mut res = vec![Vec::<(char, f64)>::new(); segments];
    for ((seg, ch), count) in chars {
        res[seg].push((ch, count as f64 / total));
    }
    for seq in &mut res {
        seq.sort_unstable_by(|(k1, _), (k2, _)| k1.cmp(k2));
    }
    res
}

fn chek_segment(segment: &Vec<(char, f64)>) -> (u32, f64) {
    let (target, seg) = fill_space(RUSSIAN_FREQ, segment);
    let mut min_dif: f64;
    let mut min_dif_offset = 0;
    let mut diff = 0f64;
    for i in 0..target.len() {
        diff += (target[i].1 - seg[i].1).abs();
    }
    min_dif = diff;
    for offset in 1..32u32 {
        diff = 0f64;
        for i in 0..target.len() as u32 {
            diff +=
                (target[i as usize].1 - seg[((i + offset) % target.len() as u32) as usize].1).abs();
        }
        if diff < min_dif {
            min_dif = diff;
            min_dif_offset = offset;
        }
    }
    (min_dif_offset, min_dif)
}

fn check_len(str: &str, segments: u32) -> (Vec<u32>, f64) {
    let mut diff = 0f64;
    let segs = counter(str, segments as usize);
    let mut res = Vec::<u32>::with_capacity(segments as usize);
    for seg in segs {
        let segm = chek_segment(&seg);
        res.push(segm.0);
        diff += segm.1;
    }
    (res, diff)
}

fn key_find(str: &str, max_segments: u32) -> (Vec<Vec<u32>>, f64, u32) {
    let mut keys = Vec::<Vec<u32>>::with_capacity(max_segments as usize * 2);
    let mut r = check_len(&str, 1);
    let mut min_diff = r.1;
    let mut min_diff_key = 0;
    keys.push(r.0);
    for segments in 2..=max_segments {
        r = check_len(&str, segments);
        keys.push(r.0);
        if r.1 < min_diff {
            min_diff = r.1;
            min_diff_key = segments - 1;
        }
    }
    (keys, min_diff, min_diff_key)
}
fn main() {
    let mut input = String::new();
    io::stdin().read_to_string(&mut input);
    let res = key_find(&input, 10);
    println!("{:?}", res);
}
