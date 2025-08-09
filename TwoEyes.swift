import Foundation

enum Direction { case left, right }

guard CommandLine.arguments.count >= 2 else {
	print("Usage: \(CommandLine.arguments[0]) <file_path>")
	exit(1)
}
let filePath = CommandLine.arguments[1]
let fileURL = URL(fileURLWithPath: filePath).standardizedFileURL

print("Enter direction (l/r): ", terminator: "")
fflush(stdout)
let inputData = FileHandle.standardInput.readData(ofLength: 1)
let dir: Direction
if let c = String(data: inputData, encoding: .utf8)?.lowercased().first {
	switch c {
	case "l": dir = .left
	case "r": dir = .right
	default: dir = .left
	}
} else {
	dir = .left
}

guard let data = try? Data(contentsOf: fileURL) else {
	print("Failed to read file at \(filePath)")
	exit(2)
}

print("\nFile '\(fileURL.lastPathComponent)' size \(data.count) bytes.")
print("Direction: \(dir == .left ? "Left Möbius" : "Right Möbius")\n")

func isPrintable(_ byte: UInt8) -> Bool {
	return byte >= 32 && byte <= 126
}

func formatByte(_ byte: UInt8) -> String {
	if isPrintable(byte) {
		return String(UnicodeScalar(byte))
	} else {
		return String(format: "\\x%02X", byte)
	}
}

func printLine(_ chars: [String]) {
	print(chars.joined(), terminator: "\n")
}

func leftMobiusTraversal(data: Data) {
	var left = 0
	var right = data.count - 1
	var toggle = false
	var lineChars: [String] = []

	while left <= right {
		let byte: UInt8
		if toggle {
			byte = data[right]
			right -= 1
		} else {
			byte = data[left]
			left += 1
		}
		toggle.toggle()

		lineChars.append(formatByte(byte))
		if lineChars.count == 16 {
			printLine(lineChars)
			lineChars.removeAll()
		}
	}
	if !lineChars.isEmpty {
		printLine(lineChars)
	}
}

func rightMobiusTraversal(data: Data) {
	let mid = data.count / 2
	var left = mid
	var right = mid + 1
	var toggle = false
	var lineChars: [String] = []

	while left >= 0 || right < data.count {
		var byteOpt: UInt8? = nil
		if toggle {
			if right < data.count {
				byteOpt = data[right]
				right += 1
			}
		} else {
			if left >= 0 {
				byteOpt = data[left]
				left -= 1
			}
		}
		toggle.toggle()

		if let byte = byteOpt {
			lineChars.append(formatByte(byte))
			if lineChars.count == 16 {
				printLine(lineChars)
				lineChars.removeAll()
			}
		}
	}
	if !lineChars.isEmpty {
		printLine(lineChars)
	}
}

switch dir {
case .left:
	leftMobiusTraversal(data: data)
case .right:
	rightMobiusTraversal(data: data)
}
