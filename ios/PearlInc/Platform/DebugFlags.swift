import Foundation

extension ProcessInfo {
    /// Une option de test (`-NoLogin`, `-SimulatedHinge`…) : en argument de lancement, ou, en Debug, dans le réglage
    /// `DebugFlags` de l'app. L'app lancée sur le Mac (`scripts/mac-run.sh`) ne reçoit pas ses arguments : le script
    /// les écrit là. En Release, seuls les arguments comptent, comme avant.
    func hasFlag(_ flag: String) -> Bool {
        if arguments.contains(flag) { return true }
        #if DEBUG
        return (UserDefaults.standard.string(forKey: "DebugFlags") ?? "").split(separator: " ").contains { $0 == flag }
        #else
        return false
        #endif
    }
}
