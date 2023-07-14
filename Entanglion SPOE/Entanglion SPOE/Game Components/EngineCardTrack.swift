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

extension EngineCardTrack {
    var isEmpty: Bool {
        return self.track.count == 0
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
    
    func pop() -> (EngineCard, Orientation)? {
        if let card = self.track.first,
           let orientation = self.orientation.first {
            self.track.remove(at: 0)
            self.visibility.remove(at: 0)
            self.orientation.remove(at: 0)
            return (card, orientation)
        } else {
            return nil
        }
    }
    
    func empty() -> [EngineCard] {
        var cards: [EngineCard] = []
        while let (card, _) = self.pop() {
            cards.append(card)
        }
        return cards
    }
}

extension EngineCardTrack {
    override var description: String {
        var board = ""
        for i in 0...self.numSlots - 1 {
            if i < self.track.count {
                if self.visibility[i] {
                    let o = (self.orientation[i] == .top ? "↑" : "↓")
                    board = board + "[ \(o)\(self.track[i]) ]"
                } else {
                    board = board + "[ |\(self.track[i])| ]"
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
