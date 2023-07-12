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

/** Turn phases
 
 • start → navigate+ → resolve+ → preAction → action+ → cleanup
 */
// TODO: add a postAction phase where players can exchange engine cards
enum TurnPhase {
    case start
    case navigate
    case resolve
    case preAction
    case action
    case cleanup
}

extension TurnPhase: CustomStringConvertible {
    public var description: String {
        switch self {
        case .start: return "Start"
        case .navigate: return "Navigate"
        case .resolve: return "Resolve"
        case .preAction: return "Pre-Action"
        case .action: return "Action"
        case .cleanup: return "Cleanup"
        }
    }
}

// MARK: - TurnAction

/** Turn actions
 
 • start → eventCard | pass
 
 • navigate → navigate | eventCard | pass
 
 • resolve → resolve | eventCard | pass
 
 • preAction → eventCard | pass
 
 • action → discover | mine | hire | buy | pass
 
 • cleanup → eventCard | pass
 */
enum TurnAction {
    // start, navigate, resolve, preAction, action, cleanup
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
    
    // start, navigate, resolve, preAction, cleanup
    case eventCard(QuantumEventCard)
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
        case .eventCard(let card):
            return "Play Event Card [\(card)]"
        }
    }
}

extension TurnAction {
    func isValid(for phase: TurnPhase) -> Bool {
        switch self {
        case .pass:
            return [.start, .navigate, .preAction, .action, .cleanup].contains(phase)
        case .navigate(_, _):
            return [.navigate].contains(phase)
        case .resolve(_):
            return [.resolve].contains(phase)
        case .discover(_), .mine(_), .hire(_), .buy(_):
            return [.action].contains(phase)
        case .eventCard(_):
            return [.start, .navigate, .resolve, .preAction, .cleanup].contains(phase)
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
