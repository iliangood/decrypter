use std::collections::HashMap;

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
fn main() {}
