//
//  PlanetaryDepot.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

struct PlanetaryDepot {
    enum DepotType: CaseIterable {
        case quantumDepot
        case outpostAlpha
        case outpostOmega
        case copperMineAlpha
        case copperMineBeta
        case he3MineAlpha
        case he3MineBeta
        case niodiumMine
        case nilDepot
    }
    
    let uuid = UUID()
    var depotType: DepotType
    
    init(_ depotType: DepotType) {
        self.depotType = depotType
    }
}

extension PlanetaryDepot: Hashable {
    func hash(into hasher: inout Hasher) {
        hasher.combine(self.uuid)
    }
    
    static func ==(lhs: PlanetaryDepot, rhs: PlanetaryDepot) -> Bool {
        return lhs.uuid == rhs.uuid
    }
}
