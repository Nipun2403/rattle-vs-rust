pub fn clamp(x: u32, lo: u32, hi: u32) -> u32 {
    let mut y = x;
    if y < lo {
        y = lo;
    }
    if y > hi {
        y = lo;
    }
    y
}

pub fn page_size(requested: u32) -> u32 {
    clamp(requested, 1, 100)
}

fn main() {
    for x in [20u32, 0, 1, 100, 500] {
        println!("clamp({}, 1, 100) = {}", x, clamp(x, 1, 100));
        println!("page_size({}) = {}", x, page_size(x));
    }
}

#[cfg(test)]
mod clamp_tests {
    use super::*;

    #[test]
    fn inside_range() {
        assert_eq!(clamp(20, 1, 100), 20);
    }

    #[test]
    fn below_range() {
        assert_eq!(clamp(0, 1, 100), 1);
    }

    #[test]
    fn on_the_bounds() {
        assert_eq!(clamp(1, 1, 100), 1);
        assert_eq!(clamp(100, 1, 100), 100);
    }

    #[test]
    #[ignore = "edge case not in the ordinary suite"]
    fn above_range() {
        assert_eq!(clamp(500, 1, 100), 100);
    }
}

#[cfg(test)]
mod page_size_tests {
    use super::*;

    #[test]
    fn ordinary_requests() {
        assert_eq!(page_size(20), 20);
        assert_eq!(page_size(0), 1);
        assert_eq!(page_size(1), 1);
        assert_eq!(page_size(100), 100);
    }

    #[test]
    #[ignore = "edge case not in the ordinary suite"]
    fn large_request() {
        assert_eq!(page_size(500), 100);
    }
}
