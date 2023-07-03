//
//  PirateOutpost.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/2/23.
//

import Foundation

struct PirateOutpost {
    enum OutpostType: CaseIterable {
        case alpha
        case omega
    }
    
    let uuid = UUID()
    var outpostType: OutpostType = .alpha
    var pirates: [PirateCard?] = [PirateCard?](repeating: nil, count: 3)
    
    var logger: EventLogger?
    
    init() {
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
    }
    
    mutating func embark(pirate p: PirateCard) {
        if let i = pirates.firstIndex(where: { $0 == nil }) {
            self.pirates[i] = p
        }
    }
    
    mutating func disembark(pirate p: PirateCard.CardType) -> PirateCard? {
        if let i = pirates.firstIndex(where: { $0?.cardType == p } ),
           let pirate = pirates[i] {
            pirates[i] = nil
            return pirate
        }
        return nil
    }
}
