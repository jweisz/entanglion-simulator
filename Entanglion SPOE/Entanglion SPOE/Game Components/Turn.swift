//
//  Turn.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

import GameplayKit

// MARK: TurnPhase

enum TurnPhase {
    case start
    case navigate
    case resolve
    case action
    case cleanup
}

extension TurnPhase: CustomStringConvertible {
    public var description: String {
        switch self {
        case .start: return "Start"
        case .navigate: return "Navigate"
        case .resolve: return "Resolve"
        case .action: return "Action"
        case .cleanup: return "Cleanup"
        }
    }
}

// MARK: - TurnAction

enum TurnAction {
    // start
    case pass
    
    // navigate
    case navigate(EngineCard, Spaceship)
    
    // resolve
    case resolve(EngineCardTrack)
    
    // action
    case discover(Planet)
    case mine(Planet)
    case hire(PirateCard)
    case buy(QuantumComponent)
    case jettison(ResourceStack)
    
    // navigate, resolve, or action phase
    case quantumEvent(QuantumEventCard)
}

extension TurnAction: CustomStringConvertible {
    public var description: String {
        switch self {
        case .pass: return "Pass"
        case .navigate(let card, let ship):
            return "Plan Navigation [\(card) on \(ship.color)]"
        case .resolve(let track):
            return "Resolve Navigation [\(track)]"
        case .discover(let planet):
            return "Discover [\(planet)]"
        case .mine(let planet):
            return "Mine [\(planet)]"
        case .hire(let pirate):
            return "Hire Pirate [\(pirate)]"
        case .buy(let component):
            return "Buy Component [\(component)]"
        case .jettison(let cargo):
            return "Jettison Cargo [\(cargo)]"
        case .quantumEvent(let card):
            return "Quantum Event [\(card)]"
        }
    }
}

// MARK: - Turn

class Turn: NSObject, GKGameModelUpdate {
    var action: TurnAction = .pass
    var value: Int = 0
    
    override init() {
        super.init()
    }
    
    init(_ action: TurnAction) {
        super.init()
        self.action = action
    }
    
    override public var description: String {
        return "\(self.action)"
    }
}
