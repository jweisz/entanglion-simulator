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
    var resourceLimit: Int = 6
    var eventCards: Set<QuantumEventCard> = []
    var pirateCards: Set<PirateCard> = []
    var quantumComponents: Set<QuantumComponent> = []
    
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
    
    func shipWithOrientation(_ orientation: EngineCardTrack.Orientation) -> Spaceship {
        return (orientation == .bottom) ? self.shipOne : self.shipTwo
    }
    
    func isValidTransition(via card: EngineCard, onShip ship: Spaceship) -> Bool {
        if ship == self.shipOne {
            return self.shipOne.isValidTransition(via: card, otherShipPlanet: self.shipTwo.currentPlanet)
        } else if ship == self.shipTwo {
            return self.shipTwo.isValidTransition(via: card, otherShipPlanet: self.shipOne.currentPlanet)
        } else {
            return false
        }
    }
    
    func transition(via card: EngineCard, onShip ship: Spaceship) -> (Planet, Planet) {
        if ship == self.shipOne {
            return self.shipOne.transition(via: card, otherShipPlanet: self.shipTwo.currentPlanet)
        } else if ship == self.shipTwo {
            return self.shipTwo.transition(via: card, otherShipPlanet: self.shipOne.currentPlanet)
        } else {
            fatalError("☠️ attempted transition for ship \(ship) that isn't on this team:\n\(self)")
        }
    }
}

// MARK: - Hand Management

extension Team {
    func take(engineCard card: EngineCard) {
        // this should technically not be necessary because
        // its a set, but whatever…
        if !self.engineCards.contains(card) {
            self.engineCards.insert(card)
        }
        
        // add one for team-specific PROBE
        while self.engineCards.count > GameConstants.NUM_ENGINE_CARDS_IN_HAND + 1 {
            // choose a random card to discard
            let c = self.engineCards.randomElement()
            self.discard(engineCard: c)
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
                newStack.saturatingReceive(amount: ResourceStack(copper: 1), toLimit: self.resourceLimit, withPriorities: [.copper])
            case .he3:
                newStack.saturatingReceive(amount: ResourceStack(he3: 1), toLimit: self.resourceLimit, withPriorities: [.he3])
            case .niodium:
                newStack.saturatingReceive(amount: ResourceStack(niodium: 1), toLimit: self.resourceLimit, withPriorities: [.niodium])
            }
            
            let purchasable = depot.purchasableComponents(givenResources: newStack)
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
    func acquireResources(_ rhs: ResourceStack, subjectTo depot: QuantumDepot) -> ResourceStack {
        if self.resources.count + rhs.count <= self.resourceLimit {
            self.resources.receive(amount: rhs)
            return ResourceStack()
        } else {
            // oh boy, what to take? figure out what's in the quantum depot
            // and how close we are to each item
            var componentResourcesNeeded: [QuantumComponent : ResourceStack] = [:]
            for c in depot.quantumComponents {
                componentResourcesNeeded[c] = self.resources - c.resourceCost
            }
            let sortedComponentResourcesNeeded = componentResourcesNeeded.sorted { $0.value.count < $1.value.count }
            if let cheapestComponent = sortedComponentResourcesNeeded.first {
                // the swift gorp is strong :)
                // essentially, figure out which quantum component we are closest to buying
                // and which resources we would need to buy it to determine which priorities we should
                // take the resources in
                let cheapestResources = cheapestComponent.1
                let resourcesNeeded = self.resources - cheapestResources
                var resourcePriorities: [ResourceStack.ResourceType : Int] = [:]
                resourcePriorities[.copper] = resourcesNeeded.copper
                resourcePriorities[.he3] = resourcesNeeded.he3
                resourcePriorities[.niodium] = resourcesNeeded.niodium
                let sortedResourcePriorities = resourcePriorities.sorted { $0.value < $1.value }.map { $0.0 }
                return self.resources.saturatingReceive(amount: rhs, toLimit: self.resourceLimit, withPriorities: sortedResourcePriorities)
            } else {
                // i guess there isn't a free component available? then just take the most valuable
                return self.resources.saturatingReceive(amount: rhs, toLimit: self.resourceLimit, withPriorities: [.niodium, .he3, .copper])
            }
        }
    }
    
    func hirePirate(_ pirate: PirateCard) {
        if self.pirateCards.count < 3 {
            self.pirateCards.insert(pirate)
        } else {
            // TBD space a pirate?
        }
    }
    
    func purchase(_ component: QuantumComponent) {
        self.quantumComponents.insert(component)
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
