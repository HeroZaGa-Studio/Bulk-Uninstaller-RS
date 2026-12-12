fn main() {
    println!("cargo:rerun-if-changed=bcu-ui.manifest");
    println!("cargo:rerun-if-changed=../../icons/app.ico");

    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }

    let mut res = winresource::WindowsResource::new();
    res.set_icon("../../icons/app.ico");
    res.set("ProductName", "BUninstaller RS");
    res.set("FileDescription", "BUninstaller RS");

    if std::env::var("PROFILE").as_deref() == Ok("release") {
        res.set_manifest_file("bcu-ui.manifest");
        if std::env::var("CARGO_CFG_TARGET_ENV").as_deref() == Ok("msvc") {
            println!("cargo:rustc-link-arg-bin=BUninstaller-RS=/MANIFEST:NO");
        }
    }

    res.compile().expect("failed to compile Windows resources for BUninstaller-RS");
}
