use std::cmp;

fn check_alpabet(alphabet: &[(char, f64)]) -> (bool, f64) {
    let mut check_sum = 0f64;
    for (_, freq) in alphabet {
        check_sum += freq;
    }
    check_sum -= 1f64;
    if check_sum.abs() > 0.00005 {
        return (false, check_sum);
    }
    (true, check_sum)
}

pub fn intersection(
    alphabet1: &[(char, f64)],
    alphabet2: &[(char, f64)],
) -> (Vec<(char, f64)>, Vec<(char, f64)>) {
    let mut res1 = Vec::<(char, f64)>::with_capacity(cmp::min(alphabet1.len(), alphabet2.len()));
    let mut res2 = Vec::<(char, f64)>::with_capacity(cmp::min(alphabet1.len(), alphabet2.len()));
    let mut i = 0usize;
    let mut j = 0usize;

    while i < alphabet1.len() && j < alphabet2.len() {
        match alphabet1[i].0.cmp(&alphabet2[j].0) {
            cmp::Ordering::Less => i += 1,
            cmp::Ordering::Greater => j += 1,
            cmp::Ordering::Equal => {
                res1.push(alphabet1[i]);
                res2.push(alphabet2[j]);
                i += 1;
                j += 1;
            }
        };
    }
    res1.shrink_to_fit();
    res2.shrink_to_fit();
    (res1, res2)
}

pub fn fill_space(
    alphabet1: &[(char, f64)],
    alphabet2: &[(char, f64)],
) -> (Vec<(char, f64)>, Vec<(char, f64)>) {
    let mut res1 = Vec::<(char, f64)>::with_capacity(cmp::max(alphabet1.len(), alphabet2.len()));
    let mut res2 = Vec::<(char, f64)>::with_capacity(cmp::max(alphabet1.len(), alphabet2.len()));
    let mut i = 0usize;
    let mut j = 0usize;

    while i < alphabet1.len() && j < alphabet2.len() {
        match alphabet1[i].0.cmp(&alphabet2[j].0) {
            cmp::Ordering::Less => {
                res1.push(alphabet1[i]);
                res2.push((alphabet1[i].0, 0f64));
                i += 1;
            }
            cmp::Ordering::Greater => {
                res1.push((alphabet2[j].0, 0f64));
                res2.push(alphabet2[j]);
                j += 1;
            }
            cmp::Ordering::Equal => {
                res1.push(alphabet1[i]);
                res2.push(alphabet2[j]);
                i += 1;
                j += 1;
            }
        };
    }
    while i < alphabet1.len() {
        res1.push(alphabet1[i]);
        res2.push((alphabet1[i].0, 0f64));
        i += 1;
    }
    while j < alphabet2.len() {
        res1.push((alphabet2[i].0, 0f64));
        res2.push(alphabet2[i]);
        j += 1;
    }
    res1.shrink_to_fit();
    res2.shrink_to_fit();
    (res1, res2)
}

pub const RUSSIAN_FREQ: &[(char, f64)] = &[
    ('а', 0.07978),
    ('б', 0.01592),
    ('в', 0.04533),
    ('г', 0.01687),
    ('д', 0.02977),
    ('е', 0.08483),
    ('ё', 0.00013),
    ('ж', 0.00940),
    ('з', 0.01641),
    ('и', 0.07367),
    ('й', 0.01208),
    ('к', 0.03486),
    ('л', 0.04343),
    ('м', 0.03203),
    ('н', 0.06700),
    ('о', 0.10983),
    ('п', 0.02884),
    ('р', 0.04746),
    ('с', 0.05473),
    ('т', 0.06318),
    ('у', 0.02615),
    ('ф', 0.00267),
    ('х', 0.00966),
    ('ц', 0.00486),
    ('ч', 0.01450),
    ('ш', 0.00718),
    ('щ', 0.00361),
    ('ъ', 0.00037),
    ('ы', 0.01898),
    ('ь', 0.01735),
    ('э', 0.00331),
    ('ю', 0.00639),
    ('я', 0.02001),
];

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_russian() {
        let (res, prec) = check_alpabet(RUSSIAN_FREQ);
        println!("russain precision:{}", prec);
        assert_eq!(res, true);
    }
}
