fn main() {
    println!("cargo:rerun-if-changed=bcu-ui.manifest");
    println!("cargo:rerun-if-changed=../../assets/icons/app/app.ico");
    println!("cargo:rerun-if-changed=../../assets/icons/app/unins.ico");

    if std::env::var("CARGO_CFG_TARGET_OS").as_deref() != Ok("windows") {
        return;
    }

    let mut res = winresource::WindowsResource::new();
    res.set_icon("../../assets/icons/app/app.ico");
    res.set_icon_with_id("../../assets/icons/app/unins.ico", "2");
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
