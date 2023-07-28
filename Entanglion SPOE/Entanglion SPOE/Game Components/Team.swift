//
//  Team.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

import GameplayKit

class Team: NSObject {
    enum Color: String {
        case redBlue
        case greenYellow
    }
    
    var color: Color
    var shipOne: Spaceship
    var shipTwo: Spaceship
    var engineCards: Set<EngineCard> = []
    var probeCard: EngineCard = EngineCard(.probe)
    var resources: ResourceStack = ResourceStack()
    var resourceLimit: Int = GameConstants.MAX_RESOURCES_PER_TEAM
    var eventCards: Set<QuantumEventCard> = []
    var pirateCards: Set<PirateCard> = []
    var quantumComponents: Set<QuantumComponent> = []
    var stats: TeamStatistics = TeamStatistics(team: "")
    
    /// Returns the name of this team
    var name: String {
        switch self.color {
        case .redBlue:
            return "Rubicon/Mercurial"
        case .greenYellow:
            return "Grenada/Yearling"
        }
    }
    
    /// Returns the emoji representation for this team
    var emoji: String {
        switch self.color {
        case .redBlue:
            return "🔴🔵"
        case .greenYellow:
            return "🟢🟡"
        }
    }
    
    init(color: Color, onPlanet planet: Planet) {
        self.color = color
        switch color {
        case .redBlue:
            self.shipOne = Spaceship(color: .red, onPlanet: planet)
            self.shipTwo = Spaceship(color: .blue, onPlanet: planet)
            break
        case .greenYellow:
            self.shipOne = Spaceship(color: .green, onPlanet: planet)
            self.shipTwo = Spaceship(color: .yellow, onPlanet: planet)
            break
        }
        
        // add the probe card to the hand
        self.engineCards.insert(self.probeCard)
        
        super.init()
        
        // stats
        self.stats.team = self.emoji
        self.stats.planetsVisited.insert(planet)
    }
    
    required init(_ model: Team) {
        self.color = model.color
        self.shipOne = model.shipOne
        self.shipTwo = model.shipTwo
        self.engineCards = model.engineCards
        self.probeCard = model.probeCard
        self.resources = model.resources
        self.eventCards = model.eventCards
        self.pirateCards = model.pirateCards
        self.quantumComponents = model.quantumComponents
        
        super.init()
    }
    
    override public var description: String {
        let description = """
        \(self.emoji) Team \(self.name)
            \(self.shipOne.name) is on \(self.shipOne.currentPlanet)
            \(self.shipTwo.name) is on \(self.shipTwo.currentPlanet)
            Engine cards: \(self.engineCards)
            Resources: \(self.resources)
            Event cards: \(self.eventCards)
            Pirate cards: \(self.pirateCards)
            Quantum components: \(self.quantumComponents)
        """
        
        return description
    }
}

// MARK: - GKGameModelPlayer

extension Team: GKGameModelPlayer {
    var playerId: Int {
        switch self.color {
        case .redBlue:
            return 0
        case .greenYellow:
            return 1
        }
    }
}

// MARK: - NSCopying

extension Team: NSCopying {
    func copy(with zone: NSZone? = nil) -> Any {
        return type(of:self).init(self)
    }
}

// MARK: - Planets & Transitions

extension Team {
    var currentPlanets: (Planet, Planet) {
        return (self.shipOne.currentPlanet, self.shipTwo.currentPlanet)
    }
    
    var isInEntanglion: Bool {
        return self.currentPlanets.0.galaxy == .entanglion && self.currentPlanets.1.galaxy == .entanglion
    }
    
    var hasValidNavigationOption: Bool {
        for c in self.engineCards {
            if self.isValidTransition(via: c, onShip: self.shipOne) {
                return true
            }
            if self.isValidTransition(via: c, onShip: self.shipTwo) {
                return true
            }
        }
        
        return false
    }
    
    func shipWithOrientation(_ orientation: EngineCardTrack.Orientation) -> Spaceship {
        return (orientation == .bottom) ? self.shipOne : self.shipTwo
    }
    
    func isValidTransition(via card: EngineCard, onShip ship: Spaceship) -> Bool {
        if ship == self.shipOne {
            return self.shipOne.isValidTransition(via: card, withOtherShipOn: self.shipTwo.currentPlanet)
        } else if ship == self.shipTwo {
            return self.shipTwo.isValidTransition(via: card, withOtherShipOn: self.shipOne.currentPlanet)
        } else {
            return false
        }
    }
    
    func transition(via card: EngineCard, onShip ship: Spaceship) -> (Planet, Planet) {
        if ship == self.shipOne {
            return self.shipOne.transition(via: card, withOtherShipOn: self.shipTwo.currentPlanet)
        } else if ship == self.shipTwo {
            return self.shipTwo.transition(via: card, withOtherShipOn: self.shipOne.currentPlanet)
        } else {
            fatalError("☠️ attempted transition for ship \(ship) that isn't on this team:\n\(self)")
        }
    }
    
    func simulateNavigation(given engineCardTrack: EngineCardTrack) -> (Planet, Planet, Int) {
        var simulatedCards: Int = 0
        var shipOnePlanet: Planet = self.shipOne.currentPlanet
        var shipTwoPlanet: Planet = self.shipTwo.currentPlanet
        
        // create a copy of the track so we don't destroy it when we next()
        guard let track = engineCardTrack.copy() as? EngineCardTrack else {
            fatalError("☠️ unable to copy() EngineCardTrack")
        }
        
        while track.hasNext {
            guard let (card, orientation) = track.next() else {
                fatalError("☠️ couldn't next() from EngineCardTrack!")
            }
            
            let ship = self.shipWithOrientation(orientation)
            if case .probe = card.cardType {
                continue
            }
            
            if self.isValidTransition(via: card, onShip: ship) {
                let (newAPlanet, newBPlanet) = self.transition(via: card, onShip: ship)
                if ship == self.shipOne {
                    shipOnePlanet = newAPlanet
                    shipTwoPlanet = newBPlanet
                } else {
                    shipTwoPlanet = newAPlanet
                    shipOnePlanet = newBPlanet
                }
                
                simulatedCards = simulatedCards + 1
            } else {
                // invalid sequence, abort
                break
            }
        }
        
        return (shipOnePlanet, shipTwoPlanet, simulatedCards)
    }
}

// MARK: - Hand Management

extension Team {
    func take(engineCard card: EngineCard) {
        // add the card to my hand -- note that
        // we might be re-adding the team-specific PROBE
        // which is OK (and why we shouldn't test if the
        // card is already in the hand
        let preCount = self.engineCards.count
        self.engineCards.insert(card)
        let postCount = self.engineCards.count
        
        switch card.cardType {
        case .cnot, .h, .x, .swap:
            if preCount + 1 != postCount {
                fatalError("☠️ tried to add \(card) to hand and hand count went from \(preCount) → \(postCount)")
            }
        default:
            break
        }
        
        // sanity check that we don't have too many cards
        if self.engineCards.count > GameConstants.NUM_ENGINE_CARDS_IN_HAND + 1 {
            fatalError("☠️ i have \(self.engineCards.count) engine cards, but only \(GameConstants.NUM_ENGINE_CARDS_IN_HAND + 1) are allowed (including my PROBE)")
        }
    }
    
    func take(eventCard card: QuantumEventCard) {
        self.eventCards.insert(card)
    }
    
    func discard(engineCard card: EngineCard) {
        self.engineCards.remove(card)
    }
    
    func discard(eventCard card: QuantumEventCard) {
        self.eventCards.remove(card)
    }
}

// MARK: - Resource Management

extension Team {
    /// Choose one resource to take (from an encounter) based on the availability of items in the QuantumDepot.
    func chooseEncounterResourceType(_ rhs: ResourceStack, subjectTo depot: QuantumDepot) -> ResourceStack.ResourceType? {
        let availableResourceTypes: Set<ResourceStack.ResourceType> = rhs.possessedResourceTypes
        var priorities: [ResourceStack.ResourceType : Int] = [:]
        
        // if we gain one resource, how many quantum components does it let us buy?
        for resourceType in availableResourceTypes {
            var newStack = ResourceStack(copper: self.resources.copper, he3: self.resources.he3, niodium: self.resources.niodium)
            
            switch resourceType {
            case .copper:
                newStack.saturatingReceive(amount: ResourceStack(copper: 1), toLimit: self.resourceLimit, withResourcePriorities: [.copper])
            case .he3:
                newStack.saturatingReceive(amount: ResourceStack(he3: 1), toLimit: self.resourceLimit, withResourcePriorities: [.he3])
            case .niodium:
                newStack.saturatingReceive(amount: ResourceStack(niodium: 1), toLimit: self.resourceLimit, withResourcePriorities: [.niodium])
            }
            
            let purchasable = depot.purchasableComponents(given: newStack)
            priorities[resourceType] = purchasable.count
        }
        
        // take the resource that gets us the most number of purchasable compoents
        let sortedPriorities = priorities.sorted { $0.value > $1.value }
        guard let topPriority = sortedPriorities.first else {
            return availableResourceTypes.first
        }
        return topPriority.key
    }
    
    /// Take as many resources from rhs subject to the availability of items in the QuantumDepot.
    /// Returns the remainder of the resources not taken.
    func acquireResources(_ rhs: ResourceStack, withResourcePriorities priorities: [ResourceStack.ResourceType]) -> ResourceStack {
        if self.resources.count + rhs.count <= self.resourceLimit {
            self.resources.receive(amount: rhs)
            self.stats.resourcesAcquired = self.stats.resourcesAcquired + rhs
            return ResourceStack()
        } else {
            let before = self.resources
            let remainder = self.resources.saturatingReceive(amount: rhs, toLimit: self.resourceLimit, withResourcePriorities: [.niodium, .he3, .copper])
            let acquired = self.resources - before
            self.stats.resourcesAcquired = self.stats.resourcesAcquired + acquired
            return remainder
        }
    }
    
    var canEmbarkPirate: Bool {
        return self.pirateCards.count < GameConstants.MAX_PIRATES_PER_TEAM
    }
    
    var canHirePirate: Bool {
        return self.resources.count >= GameConstants.HIRE_PIRATE_COST && self.canEmbarkPirate
    }
    
    func embarkPirate(_ pirate: PirateCard) -> Bool {
        if !self.canEmbarkPirate {
            return false
        }
        self.pirateCards.insert(pirate)
        return true
    }
    
    func hirePirate(_ pirate: PirateCard, withResourcePriorities priorities: [ResourceStack.ResourceType]) -> Bool {
        // make sure we can make the hire
        if !self.canHirePirate {
            return false
        }
        
        // deduct resources
        if !self.resources.pay(amount: GameConstants.HIRE_PIRATE_COST, withResourcePriorities: priorities) {
            fatalError("☠️ unable to pay \(GameConstants.HIRE_PIRATE_COST) resources to hire \(pirate)")
        }
        
        // hire the pirate -- should always return true
        // because canHirePirate takes into account
        // canEmbarkPirate
        return self.embarkPirate(pirate)
    }
    
    func purchase(_ component: QuantumComponent) -> Bool {
        if !self.resources.pay(cost: component.resourceCost) {
            return false
        }
        
        self.quantumComponents.insert(component)
        
        return true
    }
}

// MARK: - Quantum Power

extension Team {
    var quantumPower: Int {
        var qp: Int = 0
        for c in self.quantumComponents {
            qp = qp + c.quantumPower
        }
        return qp
    }
}
