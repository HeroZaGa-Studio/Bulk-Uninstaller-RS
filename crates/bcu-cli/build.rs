fn main() {
    println!("cargo:rerun-if-changed=../../assets/icons/cli/cli.ico");

    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }

    let mut res = winresource::WindowsResource::new();
    res.set_icon("../../assets/icons/cli/cli.ico");
    res.set("ProductName", "BURS CLI");
    res.set("FileDescription", "BURS CLI");
    res.compile().expect("failed to compile Windows resources for BURS-CLI");
}
