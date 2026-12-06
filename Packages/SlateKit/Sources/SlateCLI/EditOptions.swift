import ArgumentParser
import Foundation

struct EditOptions: ParsableArguments {
    @Flag(name: .long, help: "Change nothing; print what would happen.")
    var dryRun = false
}
