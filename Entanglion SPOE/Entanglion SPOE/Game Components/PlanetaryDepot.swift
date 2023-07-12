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

extension PlanetaryDepot: CustomStringConvertible {
    var description: String {
        return self.depotType.description
    }
}

extension PlanetaryDepot.DepotType {
    var isPirateOutpost: Bool {
        switch self {
        case .outpostAlpha, .outpostOmega:
            return true
        default:
            return false
        }
    }
    
    var isCopperMine: Bool {
        switch self {
        case .copperMineAlpha, .copperMineBeta:
            return true
        default:
            return false
        }
    }
    
    var isHe3Mine: Bool {
        switch self {
        case .he3MineAlpha, .he3MineBeta:
            return true
        default:
            return false
        }
    }
    
    var isNiodiumMine: Bool {
        switch self {
        case .niodiumMine:
            return true
        default:
            return false
        }
    }
    
    var isMine: Bool {
        return self.isCopperMine || self.isHe3Mine || self.isNiodiumMine
    }
    
    var isQuantumDepot: Bool {
        switch self {
        case .quantumDepot:
            return true
        default:
            return false
        }
    }
}

extension PlanetaryDepot.DepotType: CustomStringConvertible {
    var description: String {
        switch self {
        case .copperMineAlpha:
            return "Copper Mine (Alpha)"
        case .copperMineBeta:
            return "Copper Mine (Beta)"
        case .he3MineAlpha:
            return "He3 Mine (Alpha)"
        case .he3MineBeta:
            return "He3 Mine (Beta)"
        case .niodiumMine:
            return "Niodium Mine"
        case .outpostAlpha:
            return "Pirate Outpost (Alpha)"
        case .outpostOmega:
            return "Pirate Outpost (Omega)"
        case .quantumDepot:
            return "Quantum Depot"
        case .nilDepot:
            return "Nil Depot"
        }
    }
}
