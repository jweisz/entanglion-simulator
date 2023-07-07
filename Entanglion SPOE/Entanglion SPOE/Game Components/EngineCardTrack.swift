//
//  EngineCardTrack.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//

import Foundation

class EngineCardTrack {
    enum Orientation {
        case top
        case bottom
    }
    
    let numSlots: Int
    
    var freeIndex: Int = 0
    var track: [EngineCard] = []
    var visibility: [Bool] = []
    var orientation: [Orientation] = []
    
    var logger: EventLogger?
    
    init() {
        self.numSlots = GameConstants.ENGINE_CARD_TRACK_SLOTS
    }
    
    init(withMaxSlots max: Int) {
        self.numSlots = max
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
        return self.freeIndex == 0
    }
    
    var isFull: Bool {
        return self.freeIndex == self.numSlots - 1
    }
    
    func play(card: EngineCard, oriented orientation: Orientation, withVisibility v: Bool) {
        if self.isFull {
            self.logger?.log("⚠️ attempted to play an engine card when all \(self.numSlots) slots were filled!")
            return
        }
        
        self.track[freeIndex] = card
        self.visibility[freeIndex] = v
        self.orientation[freeIndex] = orientation
        self.freeIndex = self.freeIndex + 1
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
            self.freeIndex = self.freeIndex - 1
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

extension EngineCardTrack: CustomStringConvertible {
    var description: String {
        var board = ""
        for i in 0...self.numSlots - 1 {
            if i < self.freeIndex {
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
