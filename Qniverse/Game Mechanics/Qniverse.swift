//
//  Qniverse.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

import GameplayKit

// MARK: QniverseStatistics

struct QniverseStatistics {
    var turnCounter: Int = 0
    var engineCardsPlayed: Int = 0
    var eventCardsPlayed: Int = 0
    var orbitalDefensesEncountered: Int = 0
    var orbitalDefensesAvoided: Int = 0
    var groundDefensesEncountered: Int = 0
    var quantumEventCounter: Int = 0
    var componentsCollected: Int = 0
    var finalDetectionRate: Int = 0
    var isWin: Bool = false
    var gameStartTime: DispatchTime = DispatchTime.now()
    var gameEndTime: DispatchTime = DispatchTime.now()
    var gameDurationSec: TimeInterval {
        let nanoTime = self.gameEndTime.uptimeNanoseconds - self.gameStartTime.uptimeNanoseconds
        return Double(nanoTime) / 1_000_000_000
    }
    var gameDurationMin: TimeInterval {
        return self.gameDurationSec / 60
    }
}

extension QniverseStatistics: CustomStringConvertible {
    public var description: String {
        let emoji = self.isWin ? "😝" : "😢"
        let winLoss = self.isWin ? "WIN" : "LOSS"
        return "\(emoji) Game ended in a \(winLoss) after \(self.turnCounter) turns. \(self.engineCardsPlayed) engine cards were played. \(self.eventCardsPlayed) event cards were played. \(self.quantumEventCounter) quantum events occurred. Orbital defenses were encountered \(self.orbitalDefensesEncountered) times, avoided \(self.orbitalDefensesAvoided) times, and ground defenses were encountered \(self.groundDefensesEncountered) times. \(self.componentsCollected) quantum components were collected. The final detection rate was \(self.finalDetectionRate). This game ran for \(self.gameDurationMin) minutes."
    }
}

extension QniverseStatistics {
    public static let csvFields: [String] = ["turnCounter", "engineCardsPlayed", "eventCardsPlayed", "orbitalDefensesEncountered", "orbitalDefensesAvoided", "groundDefensesEncountered", "quantumEventCounter", "componentsCollected", "finalDetectionRate", "isWin", "gameDurationSec", "gameDurationMin"]
    
    public static var csvHeader: String {
        return QniverseStatistics.csvFields.joined(separator: ",")
    }
    
    public var csvDescription: String {
        return "\(turnCounter),\(engineCardsPlayed),\(eventCardsPlayed),\(orbitalDefensesEncountered),\(orbitalDefensesAvoided),\(groundDefensesEncountered),\(quantumEventCounter),\(componentsCollected),\(finalDetectionRate),\(isWin),\(gameDurationSec),\(gameDurationMin)"
    }
}

// MARK: - Qniverse

class Qniverse: NSObject {
    var quantumComponentMap: QuantumComponentMap
    var detectionRate: DetectionRate = DetectionRate()
    var planetaryDefenseStack: PlanetaryDefenseStack
    var engineCardStack: EngineCardStack
    var eventCardStack: EventCardStack
    var playedEngineCards: [EngineCard] = []
    
    var rubicon: Spaceship
    var mercurial: Spaceship
    var activePlayerColor: Spaceship.Color
    var turnPhase: TurnPhase = .start
    
    var binaryDie = BinaryDie()
    var defenseDie = DefenseDie()
    var planetaryDie = PlanetaryDie()
    
    var stats: QniverseStatistics = QniverseStatistics()
    var gameLog: EventLogger?
    
    init(loggingWith logger: EventLogger? = nil) {
        // use the supplied logger?
        if let logger = logger {
            self.gameLog = logger
        }
        
        // by default, log to the console
        if self.gameLog == nil {
            self.gameLog = ConsoleEventLogger()
        }
        
        self.gameLog?.log("🚀 initializing new qniverse game")
        
        // initial setup
        self.binaryDie.logger = gameLog
        self.defenseDie.logger = gameLog
        self.planetaryDie.logger = gameLog
        
        self.quantumComponentMap = QuantumComponentMap(withLogger: gameLog)
        self.planetaryDefenseStack = PlanetaryDefenseStack(withLogger: gameLog)
        self.engineCardStack = EngineCardStack(withLogger: gameLog)
        self.eventCardStack = EventCardStack(withLogger: gameLog)
        self.rubicon = Spaceship(color: .red, withDie: self.binaryDie)
        self.mercurial = Spaceship(color: .blue, withDie: self.binaryDie)
        
        // roll dice to determine current player
        var rubiconRoll = self.defenseDie.roll()
        var mercurialRoll = self.defenseDie.roll()
        
        while rubiconRoll == mercurialRoll {
            rubiconRoll = self.defenseDie.roll()
            mercurialRoll = self.defenseDie.roll()
        }
        
        if rubiconRoll > mercurialRoll {
            self.activePlayerColor = .red
            self.gameLog?.log("🔴 goes first")
        } else {
            self.activePlayerColor = .blue
            self.gameLog?.log("🔵 goes first")
        }
        
        // call super.init() here so activeSpaceship/otherSpaceship are defined below
        super.init()
        
        // first player draws 3 engine cards
        for _ in 0..<3 {
            let card: EngineCard = self.engineCardStack.draw()
            self.activeSpaceship.engineCards.insert(card)
        }
        
        // second player draws 3 engine cards
        for _ in 0..<3 {
            let card: EngineCard = self.engineCardStack.draw()
            self.otherSpaceship.engineCards.insert(card)
        }
    }
    
    required init(_ model: Qniverse) {
        // make new dice so they don't show up as part of the game log
        self.binaryDie = BinaryDie()
        self.defenseDie = DefenseDie()
        self.planetaryDie = PlanetaryDie()
        
        self.quantumComponentMap = model.quantumComponentMap
        self.detectionRate = model.detectionRate
        self.planetaryDefenseStack = model.planetaryDefenseStack
        self.engineCardStack = model.engineCardStack
        self.eventCardStack = model.eventCardStack
        self.playedEngineCards = model.playedEngineCards
        
        guard let rubiconCopy = model.rubicon.copy() as? Spaceship else {
            fatalError("☠️ could not copy() a Spaceship")
        }
        guard let mercurialCopy = model.mercurial.copy() as? Spaceship else {
            fatalError("☠️ could not copy() a Spaceship")
        }
        
        self.rubicon = rubiconCopy
        self.mercurial = mercurialCopy
        
        self.activePlayerColor = model.activePlayerColor
        self.turnPhase = model.turnPhase
        
        self.stats = model.stats
        self.gameLog = ConsoleEventLogger() // don't copy the console log
        
        super.init()
    }
    
    override public var description: String {
        var description: String = ""
        description += "~~~ turn \(self.stats.turnCounter) [\(self.turnPhase)] ~~~\n"
        
        var boardLayout = self.playedEngineCards.map { "[ \($0) ] " }
        while boardLayout.count < 6 {
            boardLayout.append("[ ] ")
        }
        let boardLayoutDescription = boardLayout.reduce("") { (a,b) in a + b }
        description += "\(boardLayoutDescription) | Quantum Event\n"
        description += "Detection rate: \(self.detectionRate)\n"
        description += "\n"
        
        switch self.activePlayerColor {
        case .red:
            description += "🚀 \(self.rubicon)\n"
            description += "\(self.mercurial)\n"
        case .blue:
            description += "\(self.rubicon)\n"
            description += "🚀 \(self.mercurial)\n"
        }
        
        description += "\n"
        description += "\(self.engineCardStack)\n"
        description += "\(self.eventCardStack)\n"
        description += "Quantum components remaining: \(self.quantumComponentMap.remainingComponents.count)\n"
        description += "\n"
        description += "\(self.quantumComponentMap)"
        description += "~~~~~~~~~~~~~~~"
        return description
    }
}

extension Qniverse {
    func isValid(action: TurnAction, for phase: TurnPhase) -> Bool {
        var valid = false
        switch phase {
        case .start:
            if case .event(_) = action {
                valid = true
            } else if case .pass = action {
                valid = true
            }
        case .navigateFirst, .navigateSecond:
            if case .navigate(_) = action {
                valid = true
            } else if case .exchange(_) = action {
                valid = true
            } else if case .event(_) = action {
                valid = true
            } else if case .mechanic(_) = action {
                valid = true
            } else if case .pass = action {
                valid = true
            }
        case .retrieve:
            if case .retrieve = action {
                valid = true
            } else if case .pass = action {
                valid = true
            } else if case .event(let card) = action {
                if card.cardType == .bitFlipError {
                    valid = true
                }
            }
        }
        
        return valid
    }
    
    func performTurnAction(_ action: TurnAction) {
        switch action {
        case .exchange(let engineCard):
            self.performExchange(engineCard)
        case .navigate(let engineCard):
            self.performNavigate(engineCard)
        case .pass:
            // no-op
            return
        case .event(let eventCard):
            self.performEventCard(eventCard)
        case .mechanic(let engineCard):
            self.performMechanic(engineCard)
        case .retrieve:
            self.performRetrieve()
        }
    }
    
    func performExchange(_ card: EngineCard) {
        // remove the card from hand
        self.activeSpaceship.engineCards.remove(card)
        
        // discard it
        self.engineCardStack.discard(card: card)
        
        // draw a new card
        let newCard = self.engineCardStack.draw()
        
        // put it in hand
        self.activeSpaceship.engineCards.insert(newCard)
        
        self.gameLog?.log("🔀 exchanged engine card \(card) for \(newCard)")
    }
    
    func performNavigate(_ card: EngineCard) {
        // keep stats
        self.stats.engineCardsPlayed = self.stats.engineCardsPlayed + 1
        
        // remove the card from hand
        self.activeSpaceship.engineCards.remove(card)
        
        // add it to the engine card circuit
        self.playedEngineCards.append(card)
        
        // draw a replacement
        let newCard = self.engineCardStack.draw()
        self.activeSpaceship.engineCards.insert(newCard)
        
        // if this is a CNOT, make ourselves the lead
        if card.cardType == .cnot {
            self.activeSpaceship.isLead = true
            self.otherSpaceship.isLead = false
        }
        
        // if this is a SWAP and we are in entanglion, switch the lead/support ships
        if card.cardType == .swap && self.activeSpaceship.currentGalaxy == .entanglion {
            self.activeSpaceship.isLead = !self.activeSpaceship.isLead
            self.otherSpaceship.isLead = !self.otherSpaceship.isLead
        }
        
        // figure out which planets to transition to
        let (newOurPlanet, newTheirPlanet) = self.activeSpaceship.transition(via: card, otherShipPlanet: self.otherSpaceship.currentPlanet)
        
        // move the ships
        let oldOurPlanet = self.activeSpaceship.currentPlanet
        let oldTheirPlanet = self.otherSpaceship.currentPlanet
        self.activeSpaceship.currentPlanet = newOurPlanet
        self.otherSpaceship.currentPlanet = newTheirPlanet
        
        // log the action
        self.gameLog?.log("🚀 used \(card) to navigate ships from [\(oldOurPlanet), \(oldTheirPlanet)] to [\(newOurPlanet), \(newTheirPlanet)], and drew \(newCard) as a replacement")
        
        // figure out if a quantum event occurred
        if self.playedEngineCards.count == 6 {
            self.performQuantumEvent()
        }
    }
    
    func performMechanic(_ card: EngineCard) {
        // keep stats
        self.stats.engineCardsPlayed = self.stats.engineCardsPlayed + 1
        
        // remove the card from hand
        self.activeSpaceship.mechanicCards.remove(card)
        
        // add it to the engine card circuit
        self.playedEngineCards.append(card)
        
        // if this is a CNOT, make ourselves the lead
        if card.cardType == .cnot {
            self.activeSpaceship.isLead = true
            self.otherSpaceship.isLead = false
        }
        
        // if this is a SWAP and we are in entanglion, switch the lead/support ships
        if card.cardType == .swap && self.activeSpaceship.currentGalaxy == .entanglion {
            self.activeSpaceship.isLead = !self.activeSpaceship.isLead
            self.otherSpaceship.isLead = !self.otherSpaceship.isLead
        }
        
        // figure out which planets to transition to
        let (newOurPlanet, newTheirPlanet) = self.activeSpaceship.transition(via: card, otherShipPlanet: self.otherSpaceship.currentPlanet)
        
        // move the ships
        let oldOurPlanet = self.activeSpaceship.currentPlanet
        let oldTheirPlanet = self.otherSpaceship.currentPlanet
        self.activeSpaceship.currentPlanet = newOurPlanet
        self.otherSpaceship.currentPlanet = newTheirPlanet
        
        // log the action
        self.gameLog?.log("👩‍🔧 used \(card) to navigate ships from [\(oldOurPlanet), \(oldTheirPlanet)] to [\(newOurPlanet), \(newTheirPlanet)]")
        
        // figure out if a quantum event occurred
        if self.playedEngineCards.count == 6 {
            self.performQuantumEvent()
        }
    }
    
    func drawAndPlayEventCard() {
        let card = self.eventCardStack.draw()
        
        // if this is meant to be kept in hand, add it to the hand
        if card.cardType == .bitFlipError || card.cardType == .heisenberg || card.cardType == .theMechanic {
            self.gameLog?.log("🃏 adding \(card.cardType) to my hand")
            self.activeSpaceship.eventCards.insert(card)
        } else {
            // discard the card
            self.eventCardStack.discard(card: card)
            
            // and perform the action
            self.performEventCard(card)
        }
    }
    
    func performEventCard(_ card: EventCard) {
        // remove card from hand if it is one of the ones played from the hand
        switch card.cardType {
        case .bitFlipError, .heisenberg, .theMechanic:
            self.gameLog?.log("🃏 playing event card \(card)")
            self.activeSpaceship.eventCards.remove(card)
            self.eventCardStack.discard(card: card)
            
            // keep track of the stat
            self.stats.eventCardsPlayed = self.stats.eventCardsPlayed + 1
        default:
            break
        }
        
        // do the card's action
        switch card.cardType {
        case .quantumTunnel:
            // Move your ship to the same planet as the other ship in your squad.
            self.activeSpaceship.currentPlanet = self.otherSpaceship.currentPlanet
            self.gameLog?.log("🕳 quantum tunnel: moving my ship to \(self.otherSpaceship.currentPlanet) where my squadmate is")
        case .waveFunctionCollapse:
            // Reduce the detection rate by 1.
            self.detectionRate = self.detectionRate.previous
            self.gameLog?.log("⚛️ wave function collapse: reducing detection rate by 1")
        case .bitFlipError:
            // Keep this card in your hand until you wish to play it. Play this card during the Retrieval phase of your turn. When you play this card, you may skip drawing a Defense card and assume the Retrieval mission was successful.
            let components = self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet)
            guard let component = components.first else {
                fatalError("☠️ tried to play bitFlipError on a planet with no components")
            }
            
            // take the component and remove it from the planet
            self.activeSpaceship.quantumComponents.insert(component)
            _ = self.quantumComponentMap.removeComponent(from: self.activeSpaceship.currentPlanet)
            self.gameLog?.log("⚡️ bit flip error: bypassing defenses and retrieved \(component)")
        case .quantumExchange:
            // Exchange one Engine card with the other player. You must exchange one card. If a player does not possess any Engine cards, that player must draw one Engine card first.
            let myCard = self.activeSpaceship.engineCards.removeFirst()
            let theirCard = self.otherSpaceship.engineCards.removeFirst()
            self.activeSpaceship.engineCards.insert(theirCard)
            self.otherSpaceship.engineCards.insert(myCard)
            self.gameLog?.log("🔀 quantum exchange: exchanged \(myCard) for \(theirCard)")
        case .heisenberg:
            // Keep this card in your hand until you wish to play it. Play this card during the Navigate phase of your turn, when your ships are in the Entanglion galaxy. When you play this card, roll the Defense die. Add 3 to that value and move both ships to the planet with that number.
            if self.activeSpaceship.currentGalaxy != .entanglion {
                fatalError("☠️ attempted to play heisenberg when not in entanglion!")
            }
            
            let randomPlanet = self.planetaryDie.randomEntanglionPlanet()
            self.activeSpaceship.currentPlanet = randomPlanet
            self.otherSpaceship.currentPlanet = randomPlanet
            self.gameLog?.log("🎓 heizenberg: teleported both ships to \(randomPlanet)")
        case .spookyAction:
            // Collect the quantum components from your ship, place them face down, and shuffle them. Select one component. Roll the Binary and Retrieval dice, add their values together, and then add 1. Place the quantum component on the planet with that number. Return the rest of the components to your ship.
            if self.activeSpaceship.quantumComponents.count > 0 {
                let component = self.activeSpaceship.quantumComponents.removeFirst()
                var emptyPlanets: Set<Planet> = []
                for planet in Planet.allPlanets {
                    if self.quantumComponentMap.components(on: planet).isEmpty {
                        emptyPlanets.insert(planet)
                    }
                }
                let randomPlanet = emptyPlanets.randomElement()
                self.quantumComponentMap.componentLocations[component] = randomPlanet
                self.gameLog?.log("👻 spooky action: lost my \(component) to \(randomPlanet)")
            } else {
                self.gameLog?.log("👻 spooky action: no quantum components to lose!")
            }
        case .theMechanic:
            // Keep this card in your hand until you wish to play it. Play this card during the Navigate phase of your turn. When you play this card, you may draw three Engine cards and play up to two of them. Discard the remaining Engine cards.
            let first = self.engineCardStack.draw()
            let second = self.engineCardStack.draw()
            let third = self.engineCardStack.draw()
            self.activeSpaceship.mechanicCards.insert(first)
            self.activeSpaceship.mechanicCards.insert(second)
            self.activeSpaceship.mechanicCards.insert(third)
            self.gameLog?.log("👩‍🔧 the mechanic: drew \(first), \(second), and \(third), will consider playing 2 of them")
        case .quantumShuffle:
            self.gameLog?.log("🔀 quantum shuffle, shuffling event card stack and drawing another card")
            
            // Reshuffle the Event card stack and draw another Event card.
            self.eventCardStack.shuffle()
            self.drawAndPlayEventCard()
        }
    }
    
    func performRetrieve() {
        let components = self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet)
        
        // pick a random component in case there is more than one
        guard let component = components.first else {
            fatalError("☠️ attempt to retrieve a quantum component on a planet that has none")
        }
        
        self.gameLog?.log("🚀 performing retrieval mission")
        
        // figure out what kind of defenses we encountered
        let defenseCard: PlanetaryDefenseCard = self.planetaryDefenseStack.draw()
        
        switch defenseCard.cardType {
        case .orbital:
            // Roll the Defense die. If the value is 6, you have avoided the orbital defenses. Otherwise, roll the Binary die to determine to which planet your ship jumps in Centarious and increase the Detection rate by 1. If in Entanglion, both ships jump to Centarious together.
            self.gameLog?.log("🛰 orbital defenses encountered")
            self.stats.orbitalDefensesEncountered = self.stats.orbitalDefensesEncountered + 1
            
            let roll = self.defenseDie.roll()
            if roll == 6 {
                self.gameLog?.log("🚀 orbital defenses avoided!")
                self.stats.orbitalDefensesAvoided = self.stats.orbitalDefensesAvoided + 1
            } else {
                // retreat!
                let retreatPlanet = self.binaryDie.randomPlanet()
                
                // both ships move if in entanglion, otherwise just the active ship moves
                if self.activeSpaceship.currentGalaxy == .entanglion {
                    self.activeSpaceship.currentPlanet = retreatPlanet
                    self.otherSpaceship.currentPlanet = retreatPlanet
                } else {
                    self.activeSpaceship.currentPlanet = retreatPlanet
                }
                
                // increase detection rate
                self.detectionRate = self.detectionRate.next
            }
        case .ground:
            // Roll the Defense die. If the number is greater than the current Detection Rate, collect the component and add it to your ship. If the number is less than or equal to the Detection Rate, your team was captured; increase the Detection Rate by 1
            self.gameLog?.log("🔫 ground defenses encountered")
            self.stats.groundDefensesEncountered = self.stats.groundDefensesEncountered + 1
            
            // see if we are successful
            let roll = self.defenseDie.roll()
            if roll > self.detectionRate.value {
                // yay!
                self.gameLog?.log("👍 successfully retrieved \(component)")
                self.activeSpaceship.quantumComponents.insert(component)
                self.quantumComponentMap.componentLocations[component] = nil
            } else {
                // oy
                self.gameLog?.log("👎 failed to retrieve \(component)")
                self.detectionRate = self.detectionRate.next
            }
        }
    }
    
    func performQuantumEvent() {
        // keep stats
        self.stats.quantumEventCounter = self.stats.quantumEventCounter + 1
        self.gameLog?.log("⚡️ quantum event occurred!")
        
        // move the played engine cards into the discard pile of the engine card stack
        _ = self.playedEngineCards.map { self.engineCardStack.discard(card: $0) }
        self.playedEngineCards.removeAll()
        
        // draw and play event card
        self.drawAndPlayEventCard()
    }
    
    func transitionToNextTurnPhase(from action: TurnAction) {
        switch self.turnPhase {
        case .start:
            if case .event(_) = action {
                self.turnPhase = .navigateFirst
            } else if case .pass = action {
                self.turnPhase = .navigateFirst
            } else {
                fatalError("☠️ invalid action \(action) taken in turn phase \(self.turnPhase)")
            }
        case .navigateFirst:
            if case .navigate(_) = action {
                self.turnPhase = .navigateSecond
            } else if case .exchange(_) = action {
                self.turnPhase = .navigateSecond
            } else if case .event(_) = action {
                self.turnPhase = .navigateFirst
            } else if case .pass = action {
                self.turnPhase = .navigateSecond
            } else {
                fatalError("☠️ invalid action \(action) taken in turn phase \(self.turnPhase)")
            }
        case .navigateSecond:
            if case .navigate(_) = action {
                self.turnPhase = .retrieve
            } else if case .exchange(_) = action {
                self.turnPhase = .retrieve
            } else if case .event(_) = action {
                self.turnPhase = .navigateSecond
            } else if case .pass = action {
                self.turnPhase = .retrieve
            } else {
                fatalError("☠️ invalid action \(action) taken in turn phase \(self.turnPhase)")
            }
        case .retrieve:
            if case .retrieve = action {
                self.nextTurn()
            } else if case .pass = action {
                self.nextTurn()
            } else {
                fatalError("☠️ invalid action \(action) taken in turn phase \(self.turnPhase)")
            }
        }
    }
    
    func nextTurn() {
        // keep stats
        self.stats.turnCounter = self.stats.turnCounter + 1
        
        switch self.activePlayerColor {
        case .blue:
            self.activePlayerColor = .red
            self.gameLog?.log("🔴 player's turn")
        case .red:
            self.activePlayerColor = .blue
            self.gameLog?.log("🔵 player's turn")
        }
        
        self.turnPhase = .start
    }
}

// MARK: NSCopying

extension Qniverse: NSCopying {
    func copy(with zone: NSZone? = nil) -> Any {
        return type(of:self).init(self)
    }
}

// MARK: GKGameModel

extension Qniverse: GKGameModel {
    var players: [GKGameModelPlayer]? {
        return [self.rubicon, self.mercurial]
    }
    
    var activePlayer: GKGameModelPlayer? {
        return self.activeSpaceship as GKGameModelPlayer?
    }
    
    var activeSpaceship: Spaceship {
        switch self.activePlayerColor {
        case .red:
            return self.rubicon
        case .blue:
            return self.mercurial
        }
    }
    
    var otherSpaceship: Spaceship {
        switch self.activePlayerColor {
        case .red:
            return self.mercurial
        case .blue:
            return self.rubicon
        }
    }
    
    func setGameModel(_ gameModel: GKGameModel) {
        guard let gameModel = gameModel as? Qniverse else {
            fatalError("☠️ GKGameModel isn't of type Qniverse")
        }
        
        // no need to copy the dice, new dice have already been minted
        // in init(_:)
        
        self.quantumComponentMap = gameModel.quantumComponentMap
        self.detectionRate = gameModel.detectionRate
        self.planetaryDefenseStack = gameModel.planetaryDefenseStack
        self.engineCardStack = gameModel.engineCardStack
        self.eventCardStack = gameModel.eventCardStack
        self.playedEngineCards = gameModel.playedEngineCards
        
        self.rubicon.color = gameModel.rubicon.color
        self.rubicon.currentPlanet = gameModel.rubicon.currentPlanet
        self.rubicon.engineCards = gameModel.rubicon.engineCards
        self.rubicon.eventCards = gameModel.rubicon.eventCards
        self.rubicon.quantumComponents = gameModel.rubicon.quantumComponents
        self.rubicon.isLead = gameModel.rubicon.isLead
        
        self.mercurial.color = gameModel.mercurial.color
        self.mercurial.currentPlanet = gameModel.mercurial.currentPlanet
        self.mercurial.engineCards = gameModel.mercurial.engineCards
        self.mercurial.eventCards = gameModel.mercurial.eventCards
        self.mercurial.quantumComponents = gameModel.mercurial.quantumComponents
        self.mercurial.isLead = gameModel.mercurial.isLead
        
        self.activePlayerColor = gameModel.activePlayerColor
        self.turnPhase = gameModel.turnPhase
        
        self.stats = gameModel.stats
        self.gameLog = ConsoleEventLogger() // don't copy the console log
    }
    
    func gameModelUpdates(for player: GKGameModelPlayer) -> [GKGameModelUpdate]? {
        // if the player in question is not the current player, return nil
        if self.activeSpaceship.playerId != player.playerId {
            return nil
        }
        
        // if this is an end game state, return nil
        if self.isWin(for: player) || self.isLoss(for: player) {
            return nil
        }
        
        // generate all possible turn action sequences
        var allTurns: [Turn] = []
        
        // figure out what phase of the turn we're in
        switch self.turnPhase {
        case .start:
            // may PLAY EVENT CARD
            for card in self.activeSpaceship.eventCards {
                switch card.cardType {
                case .heisenberg:
                    // must be in entanglion to play the heisenberg
                    if self.activeSpaceship.currentGalaxy == .entanglion {
                        allTurns.append(Turn(.event(card)))
                    }
                case .theMechanic:
                    allTurns.append(Turn(.event(card)))
                default:
                    // other event cards not valid during this phase
                    break
                }
            }
            
            // may PASS
            allTurns.append(Turn(.pass))
            
        case .navigateFirst, .navigateSecond:
            // if the player has mechanic cards, consider only those
            if !self.activeSpaceship.mechanicCards.isEmpty {
                // how many did they play?
                if self.activeSpaceship.mechanicCards.count == 1 {
                    // they played 2 cards already, so discard the third and continue with the turn as normal
                    let card = self.activeSpaceship.mechanicCards.removeFirst()
                    self.engineCardStack.discard(card: card)
                    self.gameLog?.log("👩‍🔧 discarded the third mechanic card \(card)")
                } else {
                    // may play any of the mechanic cards
                    for card in self.activeSpaceship.mechanicCards {
                        allTurns.append(Turn(.mechanic(card)))
                    }
                    
                    return allTurns
                }
            }
            
            // may NAVIGATE, EXCHANGE, PLAY EVENT CARD, or PASS
            for card in self.activeSpaceship.engineCards {
                allTurns.append(Turn(.navigate(card)))
                allTurns.append(Turn(.exchange(card)))
            }
            
            for card in self.activeSpaceship.eventCards {
                switch card.cardType {
                case .heisenberg:
                    // must be in entanglion to play the heisenberg
                    if self.activeSpaceship.currentGalaxy == .entanglion {
                        allTurns.append(Turn(.event(card)))
                    }
                case .theMechanic:
                    allTurns.append(Turn(.event(card)))
                default:
                    // other event cards not valid during this phase
                    break
                }
            }
            
            allTurns.append(Turn(.pass))
            
        case .retrieve:
            // may RETRIEVE [if a component is present on the current planet], PASS [if no components present], or PLAY EVENT CARD
            // note: we don't allow a PASS if a RETRIEVE is possible
            let components = self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet)
            if components.count > 0 {
                allTurns.append(Turn(.retrieve))
            } else {
                allTurns.append(Turn(.pass))
            }
            
            // only bit flip error is valid here, and only if the planet has a component
            for card in self.activeSpaceship.eventCards {
                if card.cardType == .bitFlipError && self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet).count > 0 {
                    allTurns.append(Turn(.event(card)))
                }
            }
        }
        
        return allTurns
    }
    
    func apply(_ gameModelUpdate: GKGameModelUpdate) {
        guard let turn = gameModelUpdate as? Turn else {
            fatalError("☠️ attempted to apply GKGameModelUpdate that isn't a Turn")
        }
        
        // make sure the action is valid for the current phase of the turn
        if !self.isValid(action: turn.action, for: self.turnPhase) {
            fatalError("☠️ attempted to apply an invalid TurnAction \(turn.action) in turn phase \(self.turnPhase)")
        }
        
        // perform the action
        self.performTurnAction(turn.action)
        
        // move to the next phase of the turn, unless the action was playing an event or mechanic card
        switch turn.action {
        case .event(_): break
        case .mechanic(_): break
        default: self.transitionToNextTurnPhase(from: turn.action)
        }
        
        // was this a win?
        if let activePlayer = self.activePlayer {
            if self.isWin(for: activePlayer) {
                self.stats.isWin = true
            }
        }
        
        // save some stats
        self.stats.finalDetectionRate = self.detectionRate.rate
        self.stats.componentsCollected = self.activeSpaceship.quantumComponents.count + self.otherSpaceship.quantumComponents.count
        self.stats.gameEndTime = DispatchTime.now()
    }
    
    func isWin(for player: GKGameModelPlayer) -> Bool {
        // it's a win when all quantum components have been collected
        return self.quantumComponentMap.remainingComponents.count == 0
    }
    
    func isLoss(for player: GKGameModelPlayer) -> Bool {
        // it's a loss when the detection rate has reached 6
        return self.detectionRate == DetectionRate.last
    }
    
    func score(for player: GKGameModelPlayer) -> Int {
        // we use the following heuristic to determine the goodness of a state:
        // let QC_i = w_i if quantum component i is collected by either player; 0 otherwise
        // let DR = detection rate (weighted such that DR.first == 0.0 and DR.last == 1.0)
        // let CP_s = # of components present on ship s planet
        // let E_s = # of event cards held by spaceship s
        // let S = the score of the current state
        //
        // S = a_0 * \sum_i QC_i + a_1 * DR + a_2 * \sum_s CP_s + a_3 * \sum_s E_s
        
        // \sum_i QC_i
        // not all components are as good as other components; while all of them are
        // necessary, not all of them are immediately useful
        let componentWeights: [QuantumComponent.ComponentType: Double] = [
            .physicalQubits: 1.0,
            .qubitInterconnect: 1.0,
            .coolingSystem: 0.5,
            .quantumGates: 1.0,
            .quantumProgramming: 1.0,
            .quantumErrorCorrection: 1.0,
            .controlInfrastructure: 1.0,
            .magneticShielding: 0.5
        ]
        
        var sumQC: Double = 0
        
        for component in self.rubicon.quantumComponents {
            guard let w_i = componentWeights[component.componentType] else {
                fatalError("☠️ could not find weight for quantum component \(component)")
            }
            sumQC = sumQC + w_i
        }
        
        for component in self.mercurial.quantumComponents {
            guard let w_i = componentWeights[component.componentType] else {
                fatalError("☠️ could not find weight for quantum component \(component)")
            }
            sumQC = sumQC + w_i
        }
        
        // DR
        let drStep: Double = 1.0 / Double(DetectionRate.values.count)
        let dr: Double = Double(self.detectionRate.rate) * drStep
        
        // \sum_s CP_s
        let rubiconCP = self.quantumComponentMap.components(on: self.rubicon.currentPlanet).count
        let mercurialCP = self.quantumComponentMap.components(on: self.mercurial.currentPlanet).count
        let sumCP: Double = Double(rubiconCP + mercurialCP)
        
        // \sum_s E_s
        let rubiconE = self.rubicon.eventCards.count
        let mercurialE = self.mercurial.eventCards.count
        let sumE: Double = Double(rubiconE + mercurialE)
        
        // alphas
        // a_0 = weight of collected quantum components
        // a_1 = weight of detection rate
        // a_2 = weight of being on a planet with a component
        // a_3 = weight of held event cards
        let alpha0: Double = 1.5
        let alpha1: Double = -1.0
        let alpha2: Double = 4.0
        let alpha3: Double = 0.5
        
        let score: Double = alpha0 * sumQC + alpha1 * dr + alpha2 * sumCP + alpha3 * sumE
        
        // ouch, i hope this rounding doesn't affect the heuristic too much
        // so, multiply by 1000 to capture some additional decimal places
        let intScore = Int((score * 1000).rounded())
        return intScore
    }
}
