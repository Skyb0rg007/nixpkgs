#[repr(C)]
struct Test(u8, u32);

fn main() {
    println!("{}", memoffset::offset_of!(Test, 1));
}
