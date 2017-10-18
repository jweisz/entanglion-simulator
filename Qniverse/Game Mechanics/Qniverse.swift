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
    var orbitalDefensesEvaded: Int = 0
    var groundDefensesEncountered: Int = 0
    var interconnectsPerformed: Int = 0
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
        return "\(emoji) Game ended in a \(winLoss) after \(self.turnCounter) turns. \(self.engineCardsPlayed) engine cards were played. \(self.eventCardsPlayed) event cards were played. \(self.quantumEventCounter) quantum events occurred. Orbital defenses were encountered \(self.orbitalDefensesEncountered) times, evaded \(self.orbitalDefensesEvaded) times, and ground defenses were encountered \(self.groundDefensesEncountered) times. \(self.componentsCollected) quantum components were collected. \(self.interconnectsPerformed) engine card swaps were performed with qubit interconnect. The final detection rate was \(self.finalDetectionRate). This game ran for \(self.gameDurationMin) minutes."
    }
}

extension QniverseStatistics {
    public static let csvFields: [String] = ["turnCounter", "engineCardsPlayed", "eventCardsPlayed", "orbitalDefensesEncountered", "orbitalDefensesEvaded", "groundDefensesEncountered", "interconnectsPerformed", "quantumEventCounter", "componentsCollected", "finalDetectionRate", "isWin", "gameDurationSec", "gameDurationMin"]
    
    public static var csvHeader: String {
        return QniverseStatistics.csvFields.joined(separator: ",")
    }
    
    public var csvDescription: String {
        return "\(turnCounter),\(engineCardsPlayed),\(eventCardsPlayed),\(orbitalDefensesEncountered),\(orbitalDefensesEvaded),\(groundDefensesEncountered),\(interconnectsPerformed),\(quantumEventCounter),\(componentsCollected),\(finalDetectionRate),\(isWin),\(gameDurationSec),\(gameDurationMin)"
    }
}

// MARK: - Qniverse

class Qniverse: NSObject {
    var quantumComponentMap: QuantumComponentMap
    var detectionRate: DetectionRate = DetectionRate()
    var engineCardStack: EngineCardStack
    var eventCardStack: EventCardStack
    var playedEngineCards: [EngineCard] = []
    
    var rubicon: Spaceship
    var mercurial: Spaceship
    var activePlayerColor: Spaceship.Color
    var turnPhase: TurnPhase = .start
    
    var centariousDie = CentariousDie()
    var firstTurnDie = FirstTurnDie()
    var orbitalDefenseDie = OrbitalDefenseDie()
    var groundDefenseDie = GroundDefenseDie()
    var entanglionDie = EnganglionDie()
    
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
        self.centariousDie.logger = gameLog
        self.firstTurnDie.logger = gameLog
        self.orbitalDefenseDie.logger = gameLog
        self.groundDefenseDie.logger = gameLog
        self.entanglionDie.logger = gameLog
        
        self.quantumComponentMap = QuantumComponentMap(withLogger: gameLog)
        self.engineCardStack = EngineCardStack(withLogger: gameLog)
        self.eventCardStack = EventCardStack(withLogger: gameLog)
        
        let rubiconPlanet = self.centariousDie.randomPlanet()
        let mercurialPlanet = self.centariousDie.randomPlanet()
        self.rubicon = Spaceship(color: .red, onPlanet: rubiconPlanet)
        self.mercurial = Spaceship(color: .blue, onPlanet: mercurialPlanet)
        
        // roll dice to determine current player
        var rubiconRoll = self.firstTurnDie.roll()
        var mercurialRoll = self.firstTurnDie.roll()
        
        while rubiconRoll == mercurialRoll {
            rubiconRoll = self.firstTurnDie.roll()
            mercurialRoll = self.firstTurnDie.roll()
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
        self.centariousDie = CentariousDie()
        self.firstTurnDie = FirstTurnDie()
        self.orbitalDefenseDie = OrbitalDefenseDie()
        self.groundDefenseDie = GroundDefenseDie()
        self.entanglionDie = EnganglionDie()
        
        // make the orbital and defense dice optimistic because this is a cloned game state,
        // so we want to trick the AI into thinking they are awesome
        self.orbitalDefenseDie.isOptimistic = true
        self.groundDefenseDie.isOptimistic = true
        
        // copy over the rest of the game state
        self.quantumComponentMap = model.quantumComponentMap
        self.detectionRate = model.detectionRate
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
            } else if case .interconnect(_, _) = action {
                valid = true
            }
        case .navigateFirst, .navigateSecond, .navigateThird:
            if case .navigate(_) = action {
                valid = true
            } else if case .exchange(_) = action {
                valid = true
            } else if case .event(_) = action {
                valid = true
            } else if case .mechanic(_) = action {
                valid = true
            } else if case .interconnect(_, _) = action {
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
        case .interconnect(let give, let receive):
            self.performInterconnect(give: give, receive: receive)
        case .retrieve:
            self.performRetrieve()
        }
    }
    
    func performExchange(_ card: EngineCard) {
        // remove the card from hand
        self.activeSpaceship.engineCards.remove(card)
        
        // discard it
        self.engineCardStack.discard(card: card)
        
        // quantum gates: When exchanging a card during the Navigate phase, draw two replacement cards, add one to your hand, and discard the other one.
        if self.activeSpaceship.quantumComponents.containsComponent(ofType: .quantumGates) {
            let first = self.engineCardStack.draw()
            let second = self.engineCardStack.draw()
            
            // choose the card with the better score
            let chooseFirst = Qniverse(self)
            chooseFirst.activeSpaceship.engineCards.insert(first)
            
            let chooseSecond = Qniverse(self)
            chooseSecond.activeSpaceship.engineCards.insert(second)
            
            guard let chooseFirstActivePlayer = chooseFirst.activePlayer else {
                fatalError("☠️ unknown active player in Qniverse clone instance")
            }
            guard let chooseSecondActivePlayer = chooseSecond.activePlayer else {
                fatalError("☠️ unknown active player in Qniverse clone instance")
            }
            
            let chooseFirstScore = chooseFirst.score(for: chooseFirstActivePlayer)
            let chooseSecondScore = chooseSecond.score(for: chooseSecondActivePlayer)
            
            // always choose the first card, unless the second one is better
            if chooseFirstScore >= chooseSecondScore {
                self.gameLog?.log("🔀 i have quantum gates and exchanged engine card \(card) for \(first) [score: \(chooseFirstScore)], discarding \(second) [score: \(chooseSecondScore)]")
                self.activeSpaceship.engineCards.insert(first)
                self.engineCardStack.discard(card: second)
            } else {
                self.gameLog?.log("🔀 i have quantum gates and exchanged engine card \(card) for \(second) [score: \(chooseSecondScore)], discarding \(first) [score: \(chooseFirstScore)]")
                self.activeSpaceship.engineCards.insert(second)
                self.engineCardStack.discard(card: first)
            }
            
        } else {
            // draw a new card
            let newCard = self.engineCardStack.draw()
            
            // put it in hand
            self.activeSpaceship.engineCards.insert(newCard)
        
            self.gameLog?.log("🔀 exchanged engine card \(card) for \(newCard)")
        }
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
        
        // figure out which planets to transition to
        let (newOurPlanet, newTheirPlanet) = self.activeSpaceship.transition(via: card, otherShipPlanet: self.otherSpaceship.currentPlanet)
        
        // move the ships
        let oldOurPlanet = self.activeSpaceship.currentPlanet
        let oldTheirPlanet = self.otherSpaceship.currentPlanet
        self.activeSpaceship.currentPlanet = newOurPlanet
        self.otherSpaceship.currentPlanet = newTheirPlanet
        
        // log the action
        self.gameLog?.log("🚀 used \(card) to navigate ships from [\(oldOurPlanet), \(oldTheirPlanet)] to [\(newOurPlanet), \(newTheirPlanet)], and drew \(newCard) as a replacement")
        
        // perform orbital defense check if in Entanglion
        if self.activeSpaceship.currentGalaxy == .entanglion {
            // only on a new planet
            if oldOurPlanet != newOurPlanet {
                self.performOrbitalDefenseCheck()
            } else {
                self.gameLog?.log("🛰 skipping orbital defense check, ships didn't navigate to a new planet")
            }
        }
        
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
        
        // figure out which planets to transition to
        let (newOurPlanet, newTheirPlanet) = self.activeSpaceship.transition(via: card, otherShipPlanet: self.otherSpaceship.currentPlanet)
        
        // move the ships
        let oldOurPlanet = self.activeSpaceship.currentPlanet
        let oldTheirPlanet = self.otherSpaceship.currentPlanet
        self.activeSpaceship.currentPlanet = newOurPlanet
        self.otherSpaceship.currentPlanet = newTheirPlanet
        
        // log the action
        self.gameLog?.log("👩‍🔧 used \(card) to navigate ships from [\(oldOurPlanet), \(oldTheirPlanet)] to [\(newOurPlanet), \(newTheirPlanet)]")
        
        // perform orbital defense check if in Entanglion
        if self.activeSpaceship.currentGalaxy == .entanglion {
            self.performOrbitalDefenseCheck()
        }
        
        // figure out if a quantum event occurred
        if self.playedEngineCards.count == 6 {
            self.performQuantumEvent()
        }
    }
    
    func performInterconnect(give: EngineCard, receive: EngineCard) {
        // keep stats
        self.stats.interconnectsPerformed = self.stats.interconnectsPerformed + 1
        
        // swap cards
        self.activeSpaceship.engineCards.insert(receive)
        self.otherSpaceship.engineCards.remove(receive)
        
        self.activeSpaceship.engineCards.remove(give)
        self.otherSpaceship.engineCards.insert(give)
        
        // log the action
        self.gameLog?.log("🔀 qubit interconnect: swapped \(give) for \(receive)")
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
        case .bitFlipError:
            // Keep this card in your hand until you wish to play it. Play this card during the Retrieval phase of your turn. When you play this card, you may skip rolling the Entanglion die and assume the Retrieval mission was successful
            let components = self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet)
            guard let component = components.first else {
                fatalError("☠️ tried to play bitFlipError on a planet with no components")
            }
            
            // take the component and remove it from the planet
            self.activeSpaceship.quantumComponents.insert(component)
            _ = self.quantumComponentMap.removeComponent(from: self.activeSpaceship.currentPlanet)
            self.gameLog?.log("⚡️ bit flip error: bypassing defenses and retrieved \(component)")
            
        case .heisenberg:
            // Keep this card in your hand until you wish to play it. Play this card during the Navigate phase of your turn. When you play this card, roll the Entanglion die and move both ships to the planet indicated. Your ships have evaded detection by orbital defenses.
            let randomPlanet = self.entanglionDie.randomPlanet()
            self.activeSpaceship.currentPlanet = randomPlanet
            self.otherSpaceship.currentPlanet = randomPlanet
            self.gameLog?.log("🎓 heisenberg: teleported both ships to \(randomPlanet)")
            
        case .quantumExchange:
            // Exchange one Engine card with the other player. You must exchange one card.
            let myCard = self.activeSpaceship.engineCards.removeFirst()
            let theirCard = self.otherSpaceship.engineCards.removeFirst()
            self.activeSpaceship.engineCards.insert(theirCard)
            self.otherSpaceship.engineCards.insert(myCard)
            self.gameLog?.log("🔀 quantum exchange: exchanged \(myCard) for \(theirCard)")
            
        case .quantumShuffle:
            self.gameLog?.log("🔀 quantum shuffle, shuffling event card stack and drawing another card")
            
            // Reshuffle the Event card stack and draw another Event card.
            self.eventCardStack.shuffle()
            self.drawAndPlayEventCard()
            
        case .quantumTunnel:
            // Move your ship to the same planet as the other ship in your squad.
            self.activeSpaceship.currentPlanet = self.otherSpaceship.currentPlanet
            self.gameLog?.log("🕳 quantum tunnel: moving my ship to \(self.otherSpaceship.currentPlanet) where my squadmate is")
            
        case .schrödinger:
            // Increase the detection rate by 1.
            self.detectionRate = self.detectionRate.next
            self.gameLog?.log("🐈 schrödinger: increased detection rate to \(self.detectionRate)")
            
        case .spookyAction:
            // Select one of the quantum components from your ship at random. Roll the Enganglion die and place the quantum component on the planet indicated, or roll again if that planet already contains a component. Return the remaining components to your ship.
            if self.activeSpaceship.quantumComponents.count > 0 {
                let component = self.activeSpaceship.quantumComponents.removeFirst()
                var emptyPlanets: Set<Planet> = []
                for planet in Planet.planetsWithComponents {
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
            
        case .waveFunctionCollapse:
            // Reduce the detection rate by 1.
            self.detectionRate = self.detectionRate.previous
            self.gameLog?.log("⚛️ wave function collapse: reducing detection rate by 1")
        }
    }
    
    func performRetrieve() {
        let components = self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet)
        
        // pick a random component in case there is more than one
        guard let component = components.first else {
            fatalError("☠️ attempt to retrieve a quantum component on a planet that has none")
        }
        
        self.gameLog?.log("🔫 preparing away team to retrieve \(component)")
        self.stats.groundDefensesEncountered = self.stats.groundDefensesEncountered + 1
        
        // To perform a retrieval mission, roll the Entanglion die. If the outcome is greater than the current Detection Rate, collect the component and add it to your ship. Otherwise, your away team was detected; increase the Detection Rate by 1.
        let roll = self.groundDefenseDie.roll()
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
    
    func performOrbitalDefenseCheck() {
        self.gameLog?.log("🛰 orbital defenses encountered in entanglion!")
        self.stats.orbitalDefensesEncountered = self.stats.orbitalDefensesEncountered + 1
        
        var roll = self.orbitalDefenseDie.roll(withBias: self.activeSpaceship.orbitalDefenseDieBias)
        
        // magnetic shielding: You may re-roll the Orbital Defense die one time when you encounter orbital defenses.
        if roll <= self.detectionRate.value && self.activeSpaceship.quantumComponents.containsComponent(ofType: .magneticShielding) {
            self.gameLog?.log("🛡 magnetic shielding: re-rolling orbital defense die once more")
            roll = self.orbitalDefenseDie.roll(withBias: self.activeSpaceship.orbitalDefenseDieBias)
        }
        
        if roll <= self.detectionRate.value {
            self.gameLog?.log("⚠️ orbital defenses detected us, retreat!")
            var retreatPlanet: Planet? = nil
            
            // physical qubits: When detected in an Orbital Defense, choose which planet your ships jump to in Centarious instead of rolling the Centarious die.
            if self.activeSpaceship.quantumComponents.containsComponent(ofType: .physicalQubits) {
                // choose the planet with the better score
                let retreatToCentariousZero = Qniverse(self)
                retreatToCentariousZero.activeSpaceship.currentPlanet = .centariousZero
                retreatToCentariousZero.otherSpaceship.currentPlanet = .centariousZero
                
                let retreatToCentariousOne = Qniverse(self)
                retreatToCentariousOne.activeSpaceship.currentPlanet = .centariousOne
                retreatToCentariousOne.otherSpaceship.currentPlanet = .centariousOne
                
                guard let retreatToCentariousZeroActivePlayer = retreatToCentariousZero.activePlayer else {
                    fatalError("☠️ unknown active player in Qniverse clone instance")
                }
                guard let retreatToCentariousOneActivePlayer = retreatToCentariousOne.activePlayer else {
                    fatalError("☠️ unknown active player in Qniverse clone instance")
                }
                
                let retreatToCentariousZeroScore = retreatToCentariousZero.score(for: retreatToCentariousZeroActivePlayer)
                let retreatToCentariousOneScore = retreatToCentariousOne.score(for: retreatToCentariousOneActivePlayer)
                
                // always go to centarious zero, unless centarious one is better
                if retreatToCentariousOneScore > retreatToCentariousZeroScore {
                    self.gameLog?.log("⚛️ i have the physical qubits and selected to retreat to centarious one (score: \(retreatToCentariousOneScore)) over centarious zero (score: \(retreatToCentariousZeroScore))")
                    retreatPlanet = Planet.centariousOne
                } else {
                    self.gameLog?.log("⚛️ i have the physical qubits and selected to retreat to centarious zero (score: \(retreatToCentariousZeroScore)) over centarious one (score: \(retreatToCentariousOneScore))")
                    retreatPlanet = Planet.centariousZero
                }
            } else {
                // chose a random planet
                retreatPlanet = self.centariousDie.randomPlanet()
            }
            
            if let retreatPlanet = retreatPlanet {
                // retreat!
                self.activeSpaceship.currentPlanet = retreatPlanet
                self.otherSpaceship.currentPlanet = retreatPlanet
            } else {
                fatalError("☠️ didn't find a valid planet to retreat to")
            }
            
            // increase detection rate
            self.detectionRate = self.detectionRate.next
            self.gameLog?.log("🔭 detection rate increased to \(self.detectionRate)")
            
            
        } else {
            self.gameLog?.log("🚀 orbital defenses evaded")
            self.stats.orbitalDefensesEvaded = self.stats.orbitalDefensesEvaded + 1
        }
    }
    
    func performQuantumEvent() {
        // keep stats
        self.gameLog?.log("⚡️ quantum event occurred!")
        self.stats.quantumEventCounter = self.stats.quantumEventCounter + 1
        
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
            // only enable the navigateThird turn phase if the player has quantum programming
            // quantum programming: Increase the number of actions taken during the Navigate phase of your turn by one.
            if self.activeSpaceship.quantumComponents.containsComponent(ofType: .quantumProgramming) {
                if case .navigate(_) = action {
                    self.turnPhase = .navigateThird
                } else if case .exchange(_) = action {
                    self.turnPhase = .navigateThird
                } else if case .event(_) = action {
                    self.turnPhase = .navigateSecond
                } else if case .pass = action {
                    self.turnPhase = .navigateThird
                } else {
                    fatalError("☠️ invalid action \(action) taken in turn phase \(self.turnPhase)")
                }
            } else {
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
            }
        case .navigateThird:
            // next phase is always retrieve
            self.turnPhase = .retrieve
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
        
        // reset the INTERCONNECT
        self.activeSpaceship.didInterconnectThisTurn = false
        
        // switch the active player
        switch self.activePlayerColor {
        case .blue:
            self.activePlayerColor = .red
            self.gameLog?.log("🔴 player's turn")
        case .red:
            self.activePlayerColor = .blue
            self.gameLog?.log("🔵 player's turn")
        }
        
        // move to the beginning of the next turn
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
        self.engineCardStack = gameModel.engineCardStack
        self.eventCardStack = gameModel.eventCardStack
        self.playedEngineCards = gameModel.playedEngineCards
        
        self.rubicon.color = gameModel.rubicon.color
        self.rubicon.currentPlanet = gameModel.rubicon.currentPlanet
        self.rubicon.engineCards = gameModel.rubicon.engineCards
        self.rubicon.mechanicCards = gameModel.rubicon.mechanicCards
        self.rubicon.eventCards = gameModel.rubicon.eventCards
        self.rubicon.quantumComponents = gameModel.rubicon.quantumComponents
        self.rubicon.didInterconnectThisTurn = gameModel.rubicon.didInterconnectThisTurn
        
        self.mercurial.color = gameModel.mercurial.color
        self.mercurial.currentPlanet = gameModel.mercurial.currentPlanet
        self.mercurial.engineCards = gameModel.mercurial.engineCards
        self.mercurial.mechanicCards = gameModel.mercurial.mechanicCards
        self.mercurial.eventCards = gameModel.mercurial.eventCards
        self.mercurial.quantumComponents = gameModel.mercurial.quantumComponents
        self.mercurial.didInterconnectThisTurn = gameModel.mercurial.didInterconnectThisTurn
        
        self.activePlayerColor = gameModel.activePlayerColor
        self.turnPhase = gameModel.turnPhase
        
        self.stats = gameModel.stats
        self.gameLog = ConsoleEventLogger() // don't copy the console log
    }
    
    func gameModelUpdates(for player: GKGameModelPlayer) -> [GKGameModelUpdate]? {
        /// A spaceship may EVENT with Heisenberg or The Mechanic in the
        /// START or NAVIGATE phases of the turn. Playing the Bit Flip Error
        /// card is only valid during RETRIEVE and is handled separately.
        func generateEventCardTurnsForStartOrNavigate() -> [Turn] {
            var turns: [Turn] = []
            
            for card in self.activeSpaceship.eventCards {
                switch card.cardType {
                case .heisenberg:
                    turns.append(Turn(.event(card)))
                case .theMechanic:
                    turns.append(Turn(.event(card)))
                default:
                    // other event cards not valid during this phase
                    break
                }
            }
            
            return turns
        }
        
        /// A spaceship may INTERCONNECT if they have the Qubit Interconnect component, they
        /// are on the same planet as the other ship, and they haven't done an INTERCONNECT
        /// yet this turn.
        func generateInterconnectTurns() -> [Turn] {
            var turns: [Turn] = []
            
            // qubit interconnect: At any point in your turn, you may exchange one Engine card with the other player if your spaceships are orbiting the same planet.
            if self.activeSpaceship.quantumComponents.containsComponent(ofType: .qubitInterconnect)
                && !self.activeSpaceship.didInterconnectThisTurn
                && self.activeSpaceship.currentPlanet == self.otherSpaceship.currentPlanet {
                // exchange one card for another -- this set guards against having, e.g. multiple
                // H cards and generating swaps for both of them
                var validSwaps: Set<String> = []
                for card in self.activeSpaceship.engineCards {
                    for otherCard in self.otherSpaceship.engineCards {
                        // no sense in exchanging an H for an H…
                        let swap = "\(card):\(otherCard)"
                        if card.cardType != otherCard.cardType && !validSwaps.contains(swap) {
                            turns.append(Turn(.interconnect(card, otherCard)))
                            validSwaps.insert(swap)
                        }
                    }
                }
            }
            
            return turns
        }
        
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
            for turn in generateEventCardTurnsForStartOrNavigate() {
                allTurns.append(turn)
            }
            
            // may INTERCONNECT
            for turn in generateInterconnectTurns() {
                allTurns.append(turn)
            }
            
            // may PASS
            allTurns.append(Turn(.pass))
            
        case .navigateFirst, .navigateSecond, .navigateThird:
            // if the player is allowed only 1 action, disallow any actions in the navigateSecond phase
            // other than PASS.
            if self.activeSpaceship.navigateActionsAllowed < 2 && self.turnPhase == .navigateSecond {
                // must PASS
                allTurns.append(Turn(.pass))
                return allTurns
            }
            
            // if the player is allowed only 2 actions, disallow any actions in the navigateThird phase
            // other than PASS. this might happen if the player possesses both quantum gates (enabling
            // the navigateThird phase) and cooling system (reducing their actions back to 2).
            if self.activeSpaceship.navigateActionsAllowed < 3 && self.turnPhase == .navigateThird {
                // must PASS
                allTurns.append(Turn(.pass))
                return allTurns
            }
            
            // may MECHANIC [if the player has mechanic cards, consider only those]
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
            
            // may NAVIGATE or EXCHANGE
            for card in self.activeSpaceship.engineCards {
                allTurns.append(Turn(.navigate(card)))
                allTurns.append(Turn(.exchange(card)))
            }
            
            // may PLAY EVENT CARD
            for turn in generateEventCardTurnsForStartOrNavigate() {
                allTurns.append(turn)
            }
            
            // may PASS
            allTurns.append(Turn(.pass))
            
        case .retrieve:
            // may RETRIEVE [if a component is present on the current planet] or PASS [if no components present]
            // note: we don't allow a PASS if a RETRIEVE is possible
            let components = self.quantumComponentMap.components(on: self.activeSpaceship.currentPlanet)
            if components.count > 0 {
                allTurns.append(Turn(.retrieve))
            } else {
                allTurns.append(Turn(.pass))
            }
            
            // may PLAY EVENT CARD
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
        
        // move to the next phase of the turn, unless the action was EVENT, MECHANIC, or INTERCONNECT
        switch turn.action {
        case .event(_): break
        case .mechanic(_): break
        case .interconnect(_, _):
            // make sure we don't INTERCONNECT again this turn
            self.activeSpaceship.didInterconnectThisTurn = true
            break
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
        // let QC = \sum_i QC_i / |QC| = normalized quantum component weight [0.0, 1.0]
        // let DR = normalized detection rate [0.0, 1.0]
        // let CP = 1 if component present on current planet (in entanglion); 0 otherwise
        // let EC = normalized # of event cards held by both players [0.0, 0.99]
        // let E = 1 if ships are in Entanglion; 0 otherwise
        // let PE = 1 if player is in Centarious and other is in Superious; 0 otherwise [0.0, 1.0]
        // let S(s) = the score of the state s
        //
        // S(s) = { GKGameModelMaxScore if s is a winning state
        //        { a_0 * QC + a_1 * DR + a_2 * CP + a_3 * EC + a_4 * E + a_5 * PE otherwise
        //
        // note that we do NOT return GKGameModelMinScore for a losing state because
        // it forces the AI to pass every turn once the detection rate hits the second to last
        // level
        
        if self.isWin(for: player) {
            return GKGameModelMaxScore
        }
        
        // QC
        // not all components are as good as other components; while all of them are
        // necessary, not all of them are immediately useful
        let componentWeights: [QuantumComponent.ComponentType: Double] = [
            .physicalQubits: 1.0,
            .qubitInterconnect: 1.0,
            .coolingSystem: 0.80,
            .quantumGates: 1.0,
            .quantumProgramming: 1.0,
            .quantumErrorCorrection: 1.0,
            .controlInfrastructure: 1.0,
            .magneticShielding: 0.80
        ]
        
        var sumQC: Double = 0.0
        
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
        
        let QC: Double = sumQC / 7.6
        
        // DR
        let drStep: Double = 1.0 / Double(DetectionRate.values.count)
        let DR: Double = Double(self.detectionRate.rate) * drStep
        
        // CP
        // doesn't matter which ship this is, components only exist in entanglion
        let CP: Double = Double(self.quantumComponentMap.components(on: self.rubicon.currentPlanet).count)
        
        // EC
        let EC: Double = Double(self.rubicon.eventCards.count + self.mercurial.eventCards.count)
        
        // E
        var E: Double = 0.0
        if self.rubicon.currentGalaxy == .entanglion || self.mercurial.currentGalaxy == .entanglion {
            E = 1.0
        }
        
        // PE
        var PE: Double = 0.0
        if player.playerId == self.rubicon.playerId {
            if self.rubicon.currentGalaxy == .centarious && self.mercurial.currentGalaxy == .superious {
                PE = 1.0
            }
        } else {
            if self.mercurial.currentGalaxy == .centarious && self.rubicon.currentGalaxy == .superious {
                PE = 1.0
            }
        }
        
        // alphas
        let alpha0: Double = 10.0  // weight of collected quantum components
        let alpha1: Double = -3.0  // weight of detection rate
        let alpha2: Double = 2.0   // weight of being on a planet with a component
        let alpha3: Double = 0.33  // weight of held event cards
        let alpha4: Double = 1.0   // weight of being in entanglion
        let alpha5: Double = 0.0   // weight of being pre-entanglion
        
        // score!
        let score: Double = (alpha0 * QC) + (alpha1 * DR) + (alpha2 * CP) + (alpha3 * EC) + (alpha4 * E) + (alpha5 * PE)
        
        // multiply by 100 to capture some additional decimal places
        let intScore = Int((score * 100).rounded())
        
        // clip to the limits
        if intScore > GKGameModelMaxScore {
            return GKGameModelMaxScore
        } else if intScore < GKGameModelMinScore {
            return GKGameModelMinScore
        }
        
        return intScore
    }
}
