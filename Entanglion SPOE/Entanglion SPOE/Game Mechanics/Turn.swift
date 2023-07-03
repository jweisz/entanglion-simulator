//
//  Turn.swift
//  Entanglion
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

import GameplayKit

// MARK: TurnPhase

enum TurnPhase {
    case start
    case action
}

extension TurnPhase: CustomStringConvertible {
    public var description: String {
        switch self {
        case .start: return "Start"
        case .action: return "Action"
        }
    }
}

// MARK: - TurnAction

enum TurnAction {
    // start
    case pass
    case interconnect(EngineCard, EngineCard)
    
    // action
    case navigate(EngineCard, EventCard?)
    case exchange(EngineCard)
    case event(EventCard)
    case retrieve(EventCard?)
}

extension TurnAction: CustomStringConvertible {
    public var description: String {
        switch self {
        case .pass: return "Pass"
        case .interconnect(let give, let receive): return "Interconnect [give \(give), receive \(receive)]"
        case .navigate(let card, let event):
            if let event = event {
                return "Navigate [\(card)] and playing \(event)"
            } else {
                return "Navigate [\(card)]"
            }
        case .exchange(let card): return "Exchange [\(card)]"
        case .event(let card): return "Event [\(card)]"
        case .retrieve(let event):
            if let event = event {
                return "Retrieve and playing \(event)"
            } else {
                return "Retrieve"
            }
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
