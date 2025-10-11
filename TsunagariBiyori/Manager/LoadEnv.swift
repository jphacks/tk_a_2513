import Foundation

enum LoadEnvError: Error {
    case FileNotFound
}

struct LoadEnv {

    init(fileAt path: String = "\(FileManager.default.currentDirectoryPath)/.env") throws {
        guard let envPath = Bundle.main.path(forResource: ".env", ofType: nil),
              let envData = FileManager.default.contents(atPath: envPath),
              let envString = String(data: envData, encoding: .utf8) else {
            throw LoadEnvError.FileNotFound
        }
        envString
            .split(whereSeparator: { $0 == "\n" || $0 == "\r" })
            .map(String.init)
            .forEach { line in
                let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
                // Skip empty lines and comments
                guard !trimmed.isEmpty, !trimmed.hasPrefix("#") else { return }
                let parts = trimmed
                    .split(separator: "=", maxSplits: 1)
                    .map(String.init)
                guard parts.count == 2 else { return }
                let key = parts[0].trimmingCharacters(in: .whitespaces)
                let value = parts[1].trimmingCharacters(in: .whitespaces)
                setenv(key, value, 1)
            }
    }

    func value(_ key: String, _ default: String? = nil) -> String? {
        guard let value = getenv(key) else { return nil }
        return String(validatingUTF8: value)
    }
}
