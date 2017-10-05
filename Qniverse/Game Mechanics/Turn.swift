//
//  Turn.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

import GameplayKit

// MARK: TurnPhase

enum TurnPhase {
    case start
    case navigateFirst
    case navigateSecond
    case navigateThird
    case retrieve
}

extension TurnPhase: CustomStringConvertible {
    public var description: String {
        switch self {
        case .start: return "Start"
        case .navigateFirst: return "Navigate (1st card)"
        case .navigateSecond: return "Navigate (2nd card)"
        case .navigateThird: return "Navigate (3rd card)"
        case .retrieve: return "Retrieve"
        }
    }
}

// MARK: - TurnAction

enum TurnAction {
    case navigate(EngineCard)
    case exchange(EngineCard)
    case pass
    case retrieve
    case event(EventCard)
    case mechanic(EngineCard)
    case interconnect(EngineCard, EngineCard)
}

extension TurnAction: CustomStringConvertible {
    public var description: String {
        switch self {
        case .navigate(let card): return "Navigate [\(card)]"
        case .exchange(let card): return "Exchange [\(card)]"
        case .pass: return "Pass"
        case .retrieve: return "Retrieve"
        case .event(let card): return "Event [\(card)]"
        case .mechanic(let card): return "Mechanic [\(card)]"
        case .interconnect(let give, let receive): return "Interconnect [give \(give), receive \(receive)]"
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
