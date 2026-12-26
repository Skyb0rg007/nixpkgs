fn main() {
    assert!(!webpki_roots::TLS_SERVER_ROOTS.is_empty());
}

#[test]
fn has_roots() {
    main();
}
