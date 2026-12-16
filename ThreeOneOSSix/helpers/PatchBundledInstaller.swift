import Foundation

/// Copia pacotes da pasta `Patches` do bundle para a library.
enum PatchBundledInstaller {
    static func installIfNeeded(fileManager: FileManager = .default) {
        guard let root = try? PatchProjectLibrary.packageRootURL(fileManager: fileManager) else {
            log("patch: no package root")
            return
        }
        let bundle = Bundle.main

        var urls: [URL] = []
        // Procura em qualquer lugar do bundle
        if let all = bundle.urls(forResourcesWithExtension: "3105", subdirectory: nil) {
            urls += all
        }
        if let nested = bundle.urls(forResourcesWithExtension: "3105", subdirectory: "Patches") {
            urls += nested
        }
        // Também tenta .3106
        if let all6 = bundle.urls(forResourcesWithExtension: "3106", subdirectory: nil) {
            urls += all6
        }

        log("patch: found \(urls.count) bundled packages")

        for sourceURL in urls {
            let destinationURL = root.appendingPathComponent(sourceURL.lastPathComponent)
            do {
                let data = try Data(contentsOf: sourceURL, options: .mappedIfSafe)
                _ = try PatchPackageCodec.inspect(data)
                // Remove se já existir e copia de novo
                if fileManager.fileExists(atPath: destinationURL.path) {
                    try fileManager.removeItem(at: destinationURL)
                }
                try data.write(to: destinationURL, options: [.atomic, .completeFileProtection])
                log("patch: installed \(sourceURL.lastPathComponent)")
            } catch {
                log("patch: failed \(sourceURL.lastPathComponent): \(error)")
            }
        }
    }
}
