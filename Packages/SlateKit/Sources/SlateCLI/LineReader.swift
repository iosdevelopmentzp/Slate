import Foundation

enum LineReader {
    static func lines(of handle: FileHandle) -> AsyncStream<String> {
        let (lines, continuation) = AsyncStream<String>.makeStream()
        let thread = Thread {
            var buffer = Data()
            while true {
                let chunk = handle.availableData
                guard chunk.isEmpty == false else { break }
                buffer.append(chunk)
                while let newline = buffer.firstIndex(of: 0x0A) {
                    continuation.yield(String(decoding: buffer[buffer.startIndex..<newline], as: UTF8.self))
                    buffer = Data(buffer[buffer.index(after: newline)...])
                }
            }
            if buffer.isEmpty == false {
                continuation.yield(String(decoding: buffer, as: UTF8.self))
            }
            continuation.finish()
        }
        thread.start()
        return lines
    }
}
