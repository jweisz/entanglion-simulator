//
//  EventLogger.swift
//  Entanglion
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

protocol EventLogger {
    func log(_ message: String)
    func emitLog()
    func clearLog()
}

class ConsoleEventLogger: EventLogger {
    var log: [String] = []
    
    func log(_ message: String) {
        self.log.append(message)
    }
    
    func emitLog() {
        for message in self.log {
            print("\(message)")
        }
        self.clearLog()
    }
    
    func clearLog() {
        self.log.removeAll()
    }
}

class FileEventLogger: EventLogger {
    var log: [String] = []
    var logFile: FileHandle
    
    init?(to url: URL) {
        do {
            try "".write(to: url, atomically: true, encoding: .utf8)
            self.logFile = try FileHandle(forWritingTo: url)
        } catch {
            return nil
        }
    }
    
    deinit {
        self.logFile.closeFile()
    }
    
    func log(_ message: String) {
        self.log.append(message)
    }
    
    func emitLog() {
        for message in self.log {
            guard let data = "\(message)\n".data(using: .utf8) else { break }
            self.logFile.write(data)
        }
        self.clearLog()
    }
    
    func clearLog() {
        self.log.removeAll()
    }
}
