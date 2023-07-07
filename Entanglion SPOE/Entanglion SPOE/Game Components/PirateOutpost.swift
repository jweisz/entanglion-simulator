//
//  PirateOutpost.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

struct PirateOutpost {
    let uuid = UUID()
    
    var alphaPirates: Set<PirateCard> = []
    var omegaPirates: Set<PirateCard> = []
    
    var logger: EventLogger?
    
    init() {
        var pirates: [PirateCard] = []
        for p in PirateCard.CardType.allCases {
            pirates.append(PirateCard(p))
        }
        pirates.shuffle()
        
        for i in 0..<pirates.count {
            let pirate = pirates[i]
            if i % 2 == 0 {
                self.alphaPirates.insert(pirate)
            } else {
                self.omegaPirates.insert(pirate)
            }
        }
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
    }
}

extension PirateOutpost {
    func pirates(at outpost: PlanetaryDepot.DepotType) -> Set<PirateCard> {
        switch outpost {
        case .outpostAlpha:
            return alphaPirates
        case .outpostOmega:
            return omegaPirates
        default:
            return []
        }
    }
    
    @discardableResult mutating func disembark(_ pirate: PirateCard, from outpost: PlanetaryDepot.DepotType) -> PirateCard? {
        switch outpost {
        case .outpostAlpha:
            return self.alphaPirates.remove(pirate)
        case .outpostOmega:
            return self.omegaPirates.remove(pirate)
        default:
            return nil
        }
    }
    
    @discardableResult mutating func disembark(_ pirate: PirateCard) -> PirateCard? {
        if self.alphaPirates.contains(pirate) {
            return self.disembark(pirate, from: PlanetaryDepot.DepotType.outpostAlpha)
        } else if self.omegaPirates.contains(pirate) {
            return self.disembark(pirate, from:  PlanetaryDepot.DepotType.outpostOmega)
        } else {
            return nil
        }
    }
}

extension PirateOutpost: CustomStringConvertible {
    var description: String {
        return """
Outpost Alpha:
\(self.alphaPirates)

Outpost Omega:
\(self.omegaPirates)

"""
    }
}
