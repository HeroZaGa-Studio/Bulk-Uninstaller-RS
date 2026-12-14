fn main() {
    println!("cargo:rerun-if-changed=../../assets/icons/auto/auto.ico");

    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }

    let mut res = winresource::WindowsResource::new();
    res.set_icon("../../assets/icons/auto/auto.ico");
    res.set("ProductName", "BURS Automatizer");
    res.set("FileDescription", "BURS Automatizer");
    res.compile().expect("failed to compile Windows resources for BURS-Automatizer");
}
