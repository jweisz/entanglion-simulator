//
//  EngineCardTrack.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//

import Foundation

class EngineCardTrack: NSObject {
    enum Orientation {
        case top
        case bottom
    }
    
    let numSlots: Int
    
    var track: [EngineCard] = []
    var visibility: [Bool] = []
    var orientation: [Orientation] = []
    var nextIndex: Int = 0
    
    var logger: EventLogger?
    
    override init() {
        self.numSlots = GameConstants.ENGINE_CARD_TRACK_SLOTS
    }
    
    init(withMaxSlots max: Int) {
        self.numSlots = max
        super.init()
    }
    
    required init(_ model: EngineCardTrack) {
        self.numSlots = model.numSlots
        self.track = model.track
        self.visibility = model.visibility
        self.orientation = model.orientation
        self.logger = nil
        
        super.init()
    }
    
    convenience init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
    }
    
    convenience init(withLogger logger: EventLogger?, andMaxSlots maxSlots: Int) {
        self.init(withMaxSlots: maxSlots)
        self.logger = logger
    }
}

extension EngineCardTrack.Orientation: CustomStringConvertible {
    var description: String {
        switch self {
        case .top:
            return "↑"
        case .bottom:
            return "↓"
        }
    }
}

extension EngineCardTrack {
    var hasNext: Bool {
        return self.nextIndex < self.track.count
    }
    
    var isFull: Bool {
        return self.track.count == self.numSlots
    }
    
    func play(card: EngineCard, oriented orientation: Orientation, withVisibility v: Bool) {
        if self.isFull {
            self.logger?.log("⚠️ attempted to play an engine card when all \(self.numSlots) slots were filled!")
            return
        }
        
        self.track.append(card)
        self.visibility.append(v)
        self.orientation.append(orientation)
    }
    
    func play(card: EngineCard, oriented orientation: Orientation) {
        self.play(card: card, oriented: orientation, withVisibility: false)
    }
    
    func next() -> (EngineCard, Orientation)? {
        if !self.hasNext {
            return nil
        }
        
        // get the next card and its orientation
        let card = self.track[self.nextIndex]
        let orientation = self.orientation[self.nextIndex]
        
        // flip its visibility
        self.visibility[self.nextIndex] = true
        
        // move to the next index
        self.nextIndex = self.nextIndex + 1
            
        // return
        return (card, orientation)
    }
    
    func empty() -> [EngineCard] {
        let cards: [EngineCard] = self.track
        
        self.track = []
        self.visibility = []
        self.orientation = []
        self.nextIndex = 0
        
        return cards
    }
}

extension EngineCardTrack {
    override var description: String {
        var board = ""
        for i in 0...self.numSlots - 1 {
            if i < self.track.count {
                if self.visibility[i] {
                    board = board + "[ \(self.orientation[i])\(self.track[i]) ]"
                } else {
                    board = board + "[ 🌑\(self.track[i]) ]"
                }
            } else {
                board = board + "[ ]"
            }
            if i < self.numSlots - 1 {
                board = board + " "
            }
        }
        
        return board
    }
}

// MARK: NSCopying

extension EngineCardTrack: NSCopying {
    func copy(with zone: NSZone? = nil) -> Any {
        return type(of:self).init(self)
    }
}
