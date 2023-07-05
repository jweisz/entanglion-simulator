//
//  PirateOutpost.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

struct PirateOutpost {
    enum OutpostType: CaseIterable {
        case alpha
        case omega
    }
    
    let uuid = UUID()
    
    let numSlots: Int
    var outpostType: OutpostType = .alpha
    var pirates: Set<PirateCard> = []
    
    var logger: EventLogger?
    
    init() {
        self.numSlots = 3
    }
    
    init(withMaxSlots max: Int) {
        self.numSlots = max
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
    }
    
    init(withLogger logger: EventLogger?, andMaxSlots maxSlots: Int) {
        self.init(withMaxSlots: maxSlots)
        self.logger = logger
    }
    
    mutating func embark(pirate p: PirateCard) {
        if self.pirates.count > self.numSlots {
            self.logger?.log("⚠️ attempted to add a pirate to \(self.outpostType) when all \(self.numSlots) slots were filled!")
        } else {
            self.pirates.insert(p)
        }
    }
    
    mutating func disembark(pirate p: PirateCard) -> PirateCard? {
        return self.pirates.remove(p)
    }
}
