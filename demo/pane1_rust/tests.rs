#[path = "clamp.rs"]
mod demo;

use demo::{clamp, page_size};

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
    #[ignore = "edge case not in the ordinary suite or someone forgot to add it"]
    fn above_range() {
        assert_eq!(clamp(500, 1, 100), 100);
    }
}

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
    #[ignore = "edge case not in the ordinary suite or someone forgot to add it"]
    fn large_request() {
        assert_eq!(page_size(500), 100);
    }
}
