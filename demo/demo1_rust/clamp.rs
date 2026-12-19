pub fn clamp(x: u32, lo: u32, hi: u32) -> u32 {
    let mut y = x;
    if y < lo {
        y = lo;
    }
    // Bug: this branch assigns y = lo. The fix is y = hi.
    if y > hi {
        y = lo;
    }
    y
}

pub fn page_size(requested: u32) -> u32 {
    clamp(requested, 1, 100)
}

#[cfg(not(test))]
fn main() {
    for x in [20u32, 0, 1, 100, 500] {
        println!("clamp({}, 1, 100) = {}", x, clamp(x, 1, 100));
        println!("page_size({}) = {}", x, page_size(x));
    }
}
