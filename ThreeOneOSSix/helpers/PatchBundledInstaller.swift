import Foundation

/// Copia pacotes da pasta `Patches` do bundle para a library (mesma lógica do EXTERNAL 3105).
enum PatchBundledInstaller {
    static func installIfNeeded(fileManager: FileManager = .default) {
        guard let root = try? PatchProjectLibrary.packageRootURL(fileManager: fileManager) else { return }
        let bundle = Bundle.main

        var nested: [URL] = []
        nested += bundle.urls(forResourcesWithExtension: "3106", subdirectory: "Patches") ?? []
        nested += bundle.urls(forResourcesWithExtension: "3105", subdirectory: "Patches") ?? []

        var flat: [URL] = []
        flat += bundle.urls(forResourcesWithExtension: "3106", subdirectory: nil) ?? []
        flat += bundle.urls(forResourcesWithExtension: "3105", subdirectory: nil) ?? []

        var seen = Set<String>()
        let urls = (nested + flat).filter { seen.insert($0.standardizedFileURL.path).inserted }

        for sourceURL in urls {
            let destinationURL = root.appendingPathComponent(sourceURL.lastPathComponent)
            guard !fileManager.fileExists(atPath: destinationURL.path) else { continue }
            do {
                let data = try Data(contentsOf: sourceURL, options: .mappedIfSafe)
                _ = try PatchPackageCodec.inspect(data)
                try data.write(to: destinationURL, options: [.atomic, .completeFileProtection])
                log("patch: installed bundled \(sourceURL.lastPathComponent)")
            } catch {
                log("patch: skipped bundled \(sourceURL.lastPathComponent): \(error)")
            }
        }
    }
}
