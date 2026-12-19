// swiftc tools/macos/{launcher/Community,launcher/Style,tests/CommunityTests}.swift -o target/test-community && target/test-community
import Foundation

@main
struct CommunityTests {
    static func main() {
        precondition(!communitySets.isEmpty, "community sets are missing")
        precondition(Set(communitySets.map(\.id)).count == communitySets.count, "duplicate set id")

        for set in communitySets {
            precondition(!set.name.isEmpty, "\(set.id) has no name")
            precondition(!set.blob.isEmpty, "\(set.id) has an empty blob")
            // The blob must be one line of space-separated KEY='value' pairs.
            precondition(!set.blob.contains(where: \.isNewline), "\(set.id) blob is not one line")
            for pair in set.blob.split(separator: " ") {
                precondition(pair.contains("='"), "\(set.id) has a malformed pair: \(pair)")
                precondition(pair.hasSuffix("'"), "\(set.id) has an unquoted pair: \(pair)")
            }
        }

        // Matching respects both the chip (exact or family) and the memory.
        let balanced = communitySets.first { $0.id == "m1-max-32gb-balanced" }!
        precondition(balanced.matches(chip: "M1 Max", family: "M1", ram: 32))
        precondition(!balanced.matches(chip: "M1 Max", family: "M1", ram: 16))
        precondition(!balanced.matches(chip: "M1 Pro", family: "M1", ram: 32))

        // An empty chip list covers every chip. The RAM filter still applies.
        for id in ["16gb-1080p-balanced", "16gb-720p-max-fps"] {
            let preset = communitySets.first { $0.id == id }!
            precondition(preset.chips.isEmpty)
            precondition(preset.matches(chip: "M1 Pro", family: "M1", ram: 16))
            precondition(preset.matches(chip: "M2", family: "M2", ram: 16))
            precondition(preset.matches(chip: "M5 Air", family: "M5", ram: 16))
            precondition(!preset.matches(chip: "M1 Pro", family: "M1", ram: 32))
            precondition(!preset.matches(chip: "M2 Max", family: "M2", ram: 32))
            precondition(!preset.matches(chip: "M5 Air", family: "M5", ram: 32))
        }

        print("Community tests passed")
    }
}
