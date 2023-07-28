//
//  EntanglionSPOE.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

import GameplayKit

// MARK: Base class

class EntanglionSPOE: NSObject {
    var centariousDie = CentariousDie()
    var firstTurnDie = FirstTurnDie()
    var entanglionDie = EnganglionDie()
    var probeDie = ProbeDie()
    
    var depotMap: PlanetaryDepotMap
    var resourceMap: PlanetaryResourceMap
    var engineCardStack: EngineCardStack
    var eventCardStack: QuantumEventCardStack
    var quantumDepot: QuantumDepot
    var pirateOutpost: PirateOutpost
    
    var redBlueTeam: Team
    var greenYellowTeam: Team
    var redBlueEngineCardTrack: EngineCardTrack
    var greenYellowEngineCardTrack: EngineCardTrack
    
    var roundNumber: Int = 1
    
    /// Color of the team that is active during the current turn phase
    var activeTeamColor: Team.Color
    
    /// Color of the team that goes first this round
    var firstTeamColor: Team.Color
    
    var turnPhase: TurnPhase = .start
    var turnActions: [Team.Color : [TurnAction]] = [:]
    
    var stats: GameStatistics = GameStatistics()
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
        
        self.gameLog?.log("🚀 initializing new entanglion game")
        
        // initial setup
        self.centariousDie.logger = gameLog
        self.firstTurnDie.logger = gameLog
        self.entanglionDie.logger = gameLog
        self.probeDie.logger = gameLog
        
        self.depotMap = PlanetaryDepotMap(withLogger: gameLog)
        self.resourceMap = PlanetaryResourceMap(withLogger: gameLog)
        self.engineCardStack = EngineCardStack(withLogger: gameLog)
        self.eventCardStack = QuantumEventCardStack(withLogger: gameLog)
        self.quantumDepot = QuantumDepot(withLogger: gameLog)
        self.pirateOutpost = PirateOutpost(withLogger: gameLog)
        
        switch self.centariousDie.randomPlanet() {
        case .centariousZero:
            self.redBlueTeam = Team(color: .redBlue, onPlanet: .centariousZero)
            self.greenYellowTeam = Team(color: .greenYellow, onPlanet: .centariousOne)
        case .centariousOne:
            self.redBlueTeam = Team(color: .redBlue, onPlanet: .centariousOne)
            self.greenYellowTeam = Team(color: .greenYellow, onPlanet: .centariousZero)
        default:
            fatalError("☠️ Centarious die produced a planet not in Centarious!")
        }
        
        self.redBlueEngineCardTrack = EngineCardTrack(withLogger: self.gameLog)
        self.greenYellowEngineCardTrack = EngineCardTrack(withLogger: self.gameLog)
        
        // roll dice to determine current player
        var redBlueRoll = self.firstTurnDie.roll()
        var yellowGreenRoll = self.firstTurnDie.roll()
        
        while redBlueRoll == yellowGreenRoll {
            redBlueRoll = self.firstTurnDie.roll()
            yellowGreenRoll = self.firstTurnDie.roll()
        }
        
        if redBlueRoll > yellowGreenRoll {
            self.firstTeamColor = .redBlue
            self.activeTeamColor = .redBlue
            self.gameLog?.log("\(self.redBlueTeam.emoji) goes first")
        } else {
            self.firstTeamColor = .greenYellow
            self.activeTeamColor = .greenYellow
            self.gameLog?.log("\(self.greenYellowTeam.emoji) goes first")
        }
        
        // allocate some space
        self.turnActions[.redBlue] = []
        self.turnActions[.greenYellow] = []
        
        // call super.init() here so activeSpaceship/otherSpaceship are defined below
        // SPOE update: wait what?
        super.init()
        
        // first player draws engine cards
        for _ in 0..<GameConstants.NUM_ENGINE_CARDS_IN_HAND {
            let card: EngineCard = self.drawEngineCard()
            self.activeTeam.take(engineCard: card)
        }
        
        // second player draws engine cards
        for _ in 0..<GameConstants.NUM_ENGINE_CARDS_IN_HAND {
            let card: EngineCard = self.drawEngineCard()
            self.otherTeam.take(engineCard: card)
        }
    }
    
    required init(_ model: EntanglionSPOE) {
        // this method is called when the AI player wants to create simulated future
        // game states, so any EntanglionSPOE models created here are only speculative
        // and not authoritative -- they should not emit anything into a game log
        
        // make new dice so they don't show up as part of the game log
        self.centariousDie = CentariousDie()
        self.firstTurnDie = FirstTurnDie()
        self.entanglionDie = EnganglionDie()
        self.probeDie = ProbeDie()
        
        // make the orbital and defense dice optimistic because this is a cloned game state,
        // so we want to trick the AI into thinking they are awesome
        self.probeDie.isOptimistic = true
        
        // copy over the rest of the game state
        self.depotMap = model.depotMap
        self.resourceMap = model.resourceMap
        self.engineCardStack = model.engineCardStack
        self.eventCardStack = model.eventCardStack
        self.quantumDepot = model.quantumDepot
        self.pirateOutpost = model.pirateOutpost
        
        guard let redBlueTeamCopy = model.redBlueTeam.copy() as? Team else {
            fatalError("☠️ could not copy() a Team")
        }
        guard let greenYellowTeamCopy = model.greenYellowTeam.copy() as? Team else {
            fatalError("☠️ could not copy() a Team")
        }
        
        self.redBlueTeam = redBlueTeamCopy
        self.greenYellowTeam = greenYellowTeamCopy
        
        guard let redBlueEngineCardTrackCopy = model.redBlueEngineCardTrack.copy() as? EngineCardTrack else {
            fatalError("☠️ could not copy() an EngineCardTrack")
        }
        guard let greenYellowEngineCardTrackCopy = model.greenYellowEngineCardTrack.copy() as? EngineCardTrack else {
            fatalError("☠️ could not copy() an EngineCardTrack")
        }
        
        self.redBlueEngineCardTrack = redBlueEngineCardTrackCopy
        self.greenYellowEngineCardTrack = greenYellowEngineCardTrackCopy
        
        self.roundNumber = model.roundNumber
        self.activeTeamColor = model.activeTeamColor
        self.firstTeamColor = model.firstTeamColor
        self.turnPhase = model.turnPhase
        self.turnActions = model.turnActions
        
        self.stats = model.stats
        self.gameLog = nil
        
        super.init()
    }
    
    override public var description: String {
        var description: String = ""
        
        if self.isFinished() {
            description += "~~~ GAME OVER ~~~\n"
        } else {
            description += "~~~ Round \(self.roundNumber) [\(self.turnPhase)] [First: \(self.firstTeamColor)] ~~~\n"
        }
        
        description += "\(self.redBlueTeam.emoji): \(self.redBlueEngineCardTrack) | Quantum Event\n"
        description += "\(self.greenYellowTeam.emoji): \(self.greenYellowEngineCardTrack) | Quantum Event\n"
        description += "\n"
        
        switch self.activeTeamColor {
        case .redBlue:
            description += "🚀 \(self.redBlueTeam)\n"
            description += "\(self.greenYellowTeam)\n"
        case .greenYellow:
            description += "\(self.redBlueTeam)\n"
            description += "🚀 \(self.greenYellowTeam)\n"
        }
        description += "\n"
        
        description += "🪐 Depot Map:\n\(self.depotMap)\n"
        description += "⛏️ Resource Map:\n\(self.resourceMap)\n"
        description += "🏗️ Quantum Depot:\n\(self.quantumDepot)\n"
        description += "🏴‍☠️ Pirate Outposts:\n\(self.pirateOutpost)\n"
        description += "🃏 Engine Card Stack:\n\(self.engineCardStack)\n"
        description += "⚡️ Event Card Stack:\n\(self.eventCardStack)\n"
        description += "~~~~~~~~~~~~~~~"
        return description
    }
}

// MARK: Logging

extension EntanglionSPOE {
    var stateLog: URL {
        guard let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else {
            fatalError("☠️ could not get reference to ~/Desktop from the FileManager")
        }
        let simulationDir = desktop.appendingPathComponent(GameConstants.SIMULATION_DIR, isDirectory: true)
        return simulationDir.appendingPathComponent(GameConstants.GAME_STATE_LOG)
    }
    
    func logStateEvaluation(to file: URL, score: Int, explanation: String) {
        do {
            _ = try self.stateLog.checkResourceIsReachable()
        } catch {
            do {
                try "".write(to: self.stateLog, atomically: true, encoding: .utf8)
            } catch let error {
                fatalError("☠️ \(error)")
            }
        }
        
        do {
            let stateFile = try FileHandle(forUpdating: file)
            
            let logMessage = """
            -----------------------------------------------------------------
            \(self.description)
            📈 COMPUTED SCORE: \(score)
            \(explanation)
            -----------------------------------------------------------------
            """
            
            guard let data = logMessage.data(using: .utf8) else {
                fatalError("☠️ could not encode entanglion state as unicode")
            }
            
            stateFile.seekToEndOfFile()
            stateFile.write(data)
            stateFile.closeFile()
        } catch let error {
            fatalError("☠️ \(error)")
        }
    }
}

// MARK: Turn Actions

extension EntanglionSPOE {
    func drawEngineCard() -> EngineCard {
        let preCount = self.engineCardStack.cards.count
        let card = self.engineCardStack.draw()
        let postCount = self.engineCardStack.cards.count
        
        self.gameLog?.log("🃏 drew \(card) from the engine card stack")
        
        if preCount - 1 != postCount {
            fatalError("☠️ drew an engine card but the engine card stack didn't shrink: \(preCount) → \(postCount)")
        }
        
        return card
    }
    
    func discardEngineCard(_ card: EngineCard) {
        // put the card in the discard pile if it's not a team-specific PROBE
        if card.uuid != self.activeTeam.probeCard.uuid && card.uuid != self.otherTeam.probeCard.uuid {
            self.engineCardStack.discard(card)
            self.gameLog?.log("🃏 put \(card) on the engine card stack's discard pile")
        }
    }
    
    func performTurnAction(_ action: TurnAction) {
        switch action {
        case .pass:
            // no-op
            break
        case .navigate(let engineCard, let ship):
            self.performNavigate(engineCard, on: ship)
        case .resolve(let engineTrack):
            self.performResolve(engineTrack)
        case .discover(let planet):
            self.performDiscover(planet)
        case .mine(let planet):
            self.performMine(planet)
        case .hire(let pirate):
            self.performHire(pirate)
        case .buy(let component):
            self.performBuy(component)
        case .eventCard(let event):
            self.performEventCard(event)
        }
        
        // keep track that this action was taken by this player
        self.turnActions[self.activeTeamColor]?.append(action)
    }
    
    func performNavigate(_ card: EngineCard, on ship: Spaceship) {
        // stats
        self.activeTeam.stats.numNavigate = self.activeTeam.stats.numNavigate + 1
        
        // remove the card from hand
        self.activeTeam.discard(engineCard: card)
        
        // add it to the engine card track
        switch ship.color {
        case .blue, .yellow:
            self.activeEngineTrack.play(card: card, oriented: .top)
        case .red, .green:
            self.activeEngineTrack.play(card: card, oriented: .bottom)
        }

        // log the action
        self.gameLog?.log("🪐 played \(card) on ship \(ship)")

        // draw a replacement as long as this wasn't the team-specific probe
        if card != self.activeTeam.probeCard {
            let newCard = self.drawEngineCard()
            self.activeTeam.take(engineCard: newCard)

            self.gameLog?.log("🃏 drew \(newCard) as a replacement")
        } else {
            self.gameLog?.log("🛰️ team-specific PROBE played, not drawing a replacement engine card")
            self.activeTeam.stats.numTeamProbe += 1
        }

        // draw an event card if the engine track is full
        if self.activeEngineTrack.isFull {
            let newEvent = self.drawEventCard()
            self.activeTeam.take(eventCard: newEvent)
            self.gameLog?.log("\(self.activeTeam.emoji) filled their engine track and drew a quantum event card: \(newEvent)")
            self.activeTeam.stats.numEventCardDrawn += 1
        }
    }
    
    func performResolve(_ track: EngineCardTrack) {
        /// Choose a pirate from the given depot and hire them
        func chooseAndHirePirate(fromDepot depot: PlanetaryDepot) {
            var pirates: Set<PirateCard> = []
            switch depot.depotType {
            case .outpostAlpha:
                pirates = self.pirateOutpost.alphaPirates
            case .outpostOmega:
                pirates = self.pirateOutpost.alphaPirates
            default:
                break
            }
            
            if pirates.count > 0 {
                // pick randomly 😈
                let p = pirates.randomElement()
                self.performHire(p)
            }
        }
        
        /// Choose the best quantum component we can afford and buy it
        func chooseAndBuyQuantumComponent() {
            let purchasableComponents = self.quantumDepot.purchasableComponents(given: self.activeTeam.resources)
            
            // pick the one with the highest QP
            let sorted = purchasableComponents.sorted { $0.quantumPower > $1.quantumPower }
            if let c = sorted.first {
                self.performBuy(c)
            }
        }
        
        func handleEncounterIfNeeded() {
            let bothTeamsInEntanglion = self.activeTeam.isInEntanglion && self.otherTeam.isInEntanglion
            let bothTeamsSamePlanet =
                (self.activeTeam.shipOne.currentPlanet == self.activeTeam.shipTwo.currentPlanet) &&
                (self.activeTeam.shipTwo.currentPlanet == self.otherTeam.shipOne.currentPlanet) &&
                (self.otherTeam.shipOne.currentPlanet == self.otherTeam.shipTwo.currentPlanet)
            let encounter = bothTeamsInEntanglion && bothTeamsSamePlanet
            
            if !encounter {
                return
            }
            
            // encounter!
            self.activeTeam.stats.numEncounters += 1
            self.otherTeam.stats.numEncounters += 1
            
            // each team rolls the Entanglion die
            let activeTeamRoll = self.entanglionDie.roll(withBias: self.activeTeam.quantumPower)
            let otherTeamRoll = self.entanglionDie.roll(withBias: self.activeTeam.quantumPower)
            
            self.gameLog?.log("spaceship encounter! \(self.activeTeam) team rolled \(activeTeamRoll) and \(self.otherTeam) rolled \(otherTeamRoll)")
            
            if activeTeamRoll > otherTeamRoll {
                // active team won -- take one resource
                if let resourceType = self.activeTeam.chooseEncounterResourceType(self.otherTeam.resources, subjectTo: self.quantumDepot) {
                    var loot = ResourceStack()
                    
                    switch resourceType {
                    case .copper:
                        loot = ResourceStack(copper: 1)
                    case .he3:
                        loot = ResourceStack(he3: 1)
                    case .niodium:
                        loot = ResourceStack(niodium: 1)
                    }
                    
                    // transfer!
                    self.activeTeam.resources.saturatingReceive(amount: loot, toLimit: self.activeTeam.resourceLimit, withResourcePriorities: [.copper, .he3, .niodium])
                    let _ = self.otherTeam.resources.pay(cost: loot)
                    
                    self.gameLog?.log("\(self.activeTeam) won the encounter and took \(loot)")
                } else {
                    self.gameLog?.log("\(self.activeTeam) won the encounter but didn't loot a resource (\(self.otherTeam)'s resources: \(self.otherTeam.resources)")
                }
                
                // stats: active team won the encounter
                self.activeTeam.stats.numEncountersWon += 1
                
            } else if activeTeamRoll == otherTeamRoll {
                // no effect
                self.gameLog?.log("encounter was a tie, no loot transferred")
                
            } else {
                // active team lost -- lose one resource
                if let resourceType = self.otherTeam.chooseEncounterResourceType(self.activeTeam.resources, subjectTo: self.quantumDepot) {
                    var loot = ResourceStack()
                    
                    switch resourceType {
                    case .copper:
                        loot = ResourceStack(copper: 1)
                    case .he3:
                        loot = ResourceStack(he3: 1)
                    case .niodium:
                        loot = ResourceStack(niodium: 1)
                    }
                    
                    // transfer!
                    self.otherTeam.resources.saturatingReceive(amount: loot, toLimit: self.otherTeam.resourceLimit, withResourcePriorities: [.copper, .he3, .niodium])
                    let _ = self.activeTeam.resources.pay(cost: loot)
                    
                    self.gameLog?.log("\(self.activeTeam) lost the encounter, \(self.otherTeam) looted \(loot)")
                } else {
                    self.gameLog?.log("\(self.activeTeam) lost the encounter but no resource was looted (\(self.activeTeam)'s resources: \(self.activeTeam.resources)")
                }
                
                // stats: other team won the encounter
                self.otherTeam.stats.numEncountersWon += 1
            }
        }
        
        // ---
        
        // stats
        self.activeTeam.stats.numResolve = self.activeTeam.stats.numResolve + 1
        
        // pop off the first item in the engine card track
        guard let (card, orientation) = track.next() else {
            fatalError("☠️ attempted to resolve an empty EngineCardTrack!")
        }
        
        // the ship this card was played on is designated "shipA"
        let shipA = self.activeTeam.shipWithOrientation(orientation)
        let shipB = (shipA == self.activeTeam.shipOne) ? self.activeTeam.shipTwo : self.activeTeam.shipOne
        let (oldAPlanet, oldBPlanet) = (shipA.currentPlanet, shipB.currentPlanet)
        
        // if this was a PROBE, oh boy
        if case.probe = card.cardType {
            var effectiveProbe: Bool = false
            
            // only one of these should be true, in this order
            if !self.depotMap.isDiscovered(shipA.currentPlanet) {
                // if the planet is undiscovered, discover it
                self.performDiscover(shipA.currentPlanet)
                effectiveProbe = true
                
            } else if self.resourceMap.resources(on: shipA.currentPlanet).count > 0 {
                // if the planet has resouces, mine them
                self.performMine(shipA.currentPlanet)
                effectiveProbe = true
                
            } else if let d = self.depotMap.depot(on: shipA.currentPlanet) {
                // if the planet has a pirate depot, and we can hire a pirate,
                // then hire a pirate
                if d.depotType.isPirateOutpost {
                    if self.activeTeam.canHirePirate {
                        chooseAndHirePirate(fromDepot: d)
                        effectiveProbe = true
                    } else {
                        self.gameLog?.log("🏴‍☠️ arr, played a PROBE on a pirate outpost but didn't have the resources to hire!")
                    }
                }
                
            } else if let dA = self.depotMap.depot(on: shipA.currentPlanet)?.depotType, let dB = self.depotMap.depot(on: shipB.currentPlanet)?.depotType {
                // if the planet has the quantum depot, buy a component
                if dA.isQuantumDepot || dB.isQuantumDepot {
                    chooseAndBuyQuantumComponent()
                    effectiveProbe = true
                }
            }
            
            // log the action
            self.gameLog?.log("✅ resolved \(orientation)\(card)")
            
            // log whether the PROBE action was taken
            if !effectiveProbe {
                self.activeTeam.stats.numIneffectiveProbe += 1
            }
            
        } else if self.activeTeam.isValidTransition(via: card, onShip: shipA) {
            // figure out which planets to transition to
            let (newAPlanet, newBPlanet) = self.activeTeam.transition(via: card, onShip: shipA)
            
            // move the ships
            shipA.currentPlanet = newAPlanet
            shipB.currentPlanet = newBPlanet
            
            // stats
            self.activeTeam.stats.planetsVisited.insert(shipA.currentPlanet)
            self.activeTeam.stats.planetsVisited.insert(shipB.currentPlanet)
            
            // handle encounter
            handleEncounterIfNeeded()
            
            // log the action
            self.gameLog?.log("✅ resolved \(orientation)\(card) to navigate ships from [\(oldAPlanet), \(oldBPlanet)] to [\(newAPlanet), \(newBPlanet)]")
            
        } else {
            // this should force execution of the engine track to stop
            self.activeEngineTrack.nextIndex = self.activeEngineTrack.numSlots
            
            // log the action
            self.gameLog?.log("🕳️ resolved \(orientation)\(card) to navigate ships from [\(oldAPlanet), \(oldBPlanet)] but the transition was invalid so the resolve phase has ended")
            self.activeTeam.stats.numAbortedResolve += 1
        }
    }
    
    func performDiscover(_ planet: Planet) {
        if planet.galaxy != .entanglion {
            fatalError("☠️ attempted to discover a planet not in Entanglion!")
        }
        
        // stats
        self.activeTeam.stats.numDiscover = self.activeTeam.stats.numDiscover + 1
        
        let depot: PlanetaryDepot = self.depotMap.discover(planet)
        
        self.gameLog?.log("\(self.activeTeam.emoji) discovered \(depot) on \(planet)")
        
        if depot.depotType.isMine {
            // gain resources
            var resources = ResourceStack()
            if depot.depotType.isCopperMine {
                resources.copper = GameConstants.NUM_DISCOVERED_RESOURCES
            } else if depot.depotType.isHe3Mine {
                resources.he3 = GameConstants.NUM_DISCOVERED_RESOURCES
            } else if depot.depotType.isNiodiumMine {
                resources.niodium = GameConstants.NUM_DISCOVERED_RESOURCES
            }
            
            // put the remainder back on the planet
            let priorities = self.quantumDepot.resourcePriorities(given: self.activeTeam.resources)
            let remainder = self.activeTeam.acquireResources(resources, withResourcePriorities: priorities)
            self.resourceMap.addResources(remainder, to: planet)
            
        } else if depot.depotType.isPirateOutpost {
            // gain a free pirate
            let availablePirates = self.pirateOutpost.pirates(at: depot.depotType)
            
            var pirateScores: [PirateCard : Int] = [:]
            for p in availablePirates {
                let newState = EntanglionSPOE(self)
                let priorities = newState.quantumDepot.resourcePriorities(given: newState.activeTeam.resources)
                let _ = newState.activeTeam.hirePirate(p, withResourcePriorities: priorities)
                let score = newState.score(for: newState.activeTeam)
                pirateScores[p] = score
            }
            
            let sortedScores = pirateScores.sorted() { $0.value > $1.value }
            if let hiredPirateKV = sortedScores.first {
                // hire the pirate
                let hiredPirate = hiredPirateKV.key
                self.performHire(hiredPirate, wasDiscovered: true)
            } else {
                fatalError("☠️ can't hire a pirate on Discover, no pirates available at \(depot)!")
            }
        }
    }
    
    func performMine(_ planet: Planet) {
        if planet.galaxy != .entanglion {
            fatalError("☠️ attempted to mine a planet not in Entanglion!")
        }
        
        // stats
        self.activeTeam.stats.numMine = self.activeTeam.stats.numMine + 1
        
        let minedResources = self.resourceMap.resources(on: planet)
        let priorities = self.quantumDepot.resourcePriorities(given: self.activeTeam.resources)
        let remaining = self.activeTeam.acquireResources(minedResources, withResourcePriorities: priorities)
        let taken = minedResources - remaining
        self.resourceMap.updateResources(on: planet, to: remaining)
        
        self.activeTeam.stats.resourcesMined = self.activeTeam.stats.resourcesMined + taken
        
        self.gameLog?.log("\(self.activeTeam.emoji) mined \(planet) and found \(minedResources). \(taken) were taken, \(remaining) remain")
    }
    
    func performHire(_ pirate: PirateCard, wasDiscovered discovered: Bool = false) {
        // stats
        self.activeTeam.stats.numHire = self.activeTeam.stats.numHire + 1
        
        // if this is a discovered pirate, we don't need to pay the resource cost
        if discovered {
            // remove the pirate from the outpost
            if self.pirateOutpost.disembark(pirate) == nil {
                fatalError("☠️ failed to disembark \(pirate) from the pirate outpost")
            }
            
            // make sure the pirate fits
            if self.activeTeam.embarkPirate(pirate) {
                self.gameLog?.log("👨‍🚀 discovered pirate \(pirate) and brought them on board!")
            } else {
                self.gameLog?.log("👨‍🚀 discovered pirate \(pirate) but spacing them because we don't have room on board!")
            }
        } else {
            // make sure we can pay the resource cost
            if self.activeTeam.canHirePirate {
                if self.pirateOutpost.disembark(pirate) == nil {
                    fatalError("☠️ failed to disembark \(pirate) from the pirate outpost")
                }
                
                let priorities = self.quantumDepot.resourcePriorities(given: self.activeTeam.resources)
                if self.activeTeam.hirePirate(pirate, withResourcePriorities: priorities) {
                    self.gameLog?.log("\(self.activeTeam.emoji) hired \(pirate)")
                } else {
                    self.gameLog?.log("\(self.activeTeam.emoji) failed to hire \(pirate)")
                }
                
            } else {
                fatalError("☠️ tried to hire a pirate without having adequate resources: \(self.activeTeam.resources)")
            }
        }
    }
    
    func performBuy(_ component: QuantumComponent) {
        // stats
        self.activeTeam.stats.numBuy = self.activeTeam.stats.numBuy + 1
        
        if self.activeTeam.purchase(component) {
            self.quantumDepot.purchase(component)
            
            self.gameLog?.log("\(self.activeTeam.emoji) bought \(component)")
        } else {
            fatalError("💰 tried to buy \(component) without having adequate resources. cost: \(component.resourceCost), have: \(self.activeTeam.resources)")
        }
    }
    
//    func performJettison(_ resources: ResourceStack) {
//        // we always jettison from shipOne :(
//        let _ = self.activeTeam.resources.pay(cost: resources)
//        let planet = self.activeTeam.shipOne.currentPlanet
//        self.resourceMap.addResources(resources, to: planet)
//
//        self.gameLog?.log("\(self.activeTeam.emoji) jettisoned \(resources) on \(planet)")
//    }
    
    func performEventCard(_ card: QuantumEventCard) {
        // stats
        self.activeTeam.stats.numEventCard = self.activeTeam.stats.numEventCard + 1
        
        // remove card from hand
        self.gameLog?.log("🃏 playing event card \(card)")
        self.activeTeam.discard(eventCard: card)
        self.eventCardStack.discard(card)
        
        // do the card's action
        switch card.cardType {
        case .abundance:
            self.performAbundance()
        case .alchemist:
            self.performAlchemist()
        case .blackHole:
            self.performBlackHole()
        case .colorBlindness:
            self.performColorBlindness()
        case .defection:
            self.performDefection()
        case .disruptiveSabotage:
            self.performDisruptiveSabotage()
        case .hardBargain:
            self.performHardBargain()
        case .homingWarp:
            self.performHomingWarp()
        case .prosperity:
            self.performProsperity()
        case .quantumBoost:
            self.performQuantumBoost()
        case .quantumInterference:
            self.performQuantumInterference()
        case .quantumNoise:
            self.performQuantumNoise()
        case .quantumTeleporter:
            self.performQuantumTeleporter()
        case .rivalTransmogrification:
            self.performRivalTransmogrification()
        case .shuttlecraft:
            self.performShuttlecraft()
        case .spy:
            self.performSpy()
        case .teleport:
            self.performTeleport()
        case .theMechanic:
            self.performTheMechanic()
        case .tractorBeam:
            self.performTractorBeam()
        case .wormhole:
            self.performWormhole()
        }
    }
    
    func swapActiveTeamIfNeeded() -> Bool {
        var swapNeeded = true
        
        self.gameLog?.log("checking if we need to swap the turn from \(self.activeTeam.emoji) to \(self.otherTeam.emoji)")
        
        // we swap from the active team to the other team as long as the other team hadn't already passed
        if let otherTeamLastAction = self.turnActions[self.otherTeam.color]?.last {
            // if the other team passed, don't let them have another turn
            if case .pass = otherTeamLastAction {
                swapNeeded = false
            }
        }
        
        if swapNeeded {
            self.gameLog?.log("yes we do, \(self.otherTeam.emoji) has not passed yet")
            
            switch self.activeTeamColor {
            case .redBlue:
                self.activeTeamColor = .greenYellow
            case .greenYellow:
                self.activeTeamColor = .redBlue
            }
        } else {
            self.gameLog?.log("no we don't, \(self.otherTeam.emoji) passed so they do not get to take another action this turn")
        }
        
        return swapNeeded
    }

    func transitionToNextTurnPhaseIfNeeded() {
        var doTransition = false
        
        switch self.turnPhase {
        case .start:
            // start → navigate: both players have passed
            if case .pass = self.turnActions[.redBlue]?.last,
               case .pass = self.turnActions[.greenYellow]?.last {
                doTransition = true
            }
        case .navigate:
            // navigate → resolve: both players have passed
//            let redBlueTrackFull = self.redBlueEngineCardTrack.isFull
//            let yellowGreenTrackFull = self.greenYellowEngineCardTrack.isFull

            // swift awkwardness
            var redBluePassed = false
            var yellowGreenPassed = false
            if case .pass = self.turnActions[.redBlue]?.last {
                redBluePassed = true
            }
            if case .pass = self.turnActions[.greenYellow]?.last {
                yellowGreenPassed = true
            }
            
//            doTransition = (redBlueTrackFull || redBluePassed) &&
//                           (yellowGreenTrackFull || yellowGreenPassed)
            doTransition = redBluePassed && yellowGreenPassed
        case .resolve:
            // resolve → preAction: all navigation tracks are empty (e.g. they were all resolved or nav was aborted)
            doTransition = !self.redBlueEngineCardTrack.hasNext && !self.greenYellowEngineCardTrack.hasNext
        case .preAction:
            // preAction → action: both players have passed
            if case .pass = self.turnActions[.redBlue]?.last,
               case .pass = self.turnActions[.greenYellow]?.last {
                doTransition = true
            }
        case .action:
            // action → cleanup: both players have done one action
            doTransition = (self.turnActions[.redBlue]?.count ?? 0) > 0 &&
                           (self.turnActions[.greenYellow]?.count ?? 0) > 0
        case .cleanup:
            // cleanup → nextTurn(): both players have done one action
            doTransition = (self.turnActions[.redBlue]?.count ?? 0) > 0 &&
                           (self.turnActions[.greenYellow]?.count ?? 0) > 0
        }
        
        if doTransition {
            // wipe out the turnActions
            self.turnActions[.redBlue]?.removeAll()
            self.turnActions[.greenYellow]?.removeAll()
            
            // move to the next phase
            switch self.turnPhase {
            case .start:
                self.turnPhase = .navigate
            case .navigate:
                self.turnPhase = .resolve
            case .resolve:
                self.turnPhase = .preAction
            case .preAction:
                self.turnPhase = .action
            case .action:
                self.turnPhase = .cleanup
            case .cleanup:
                self.nextTurn()
            }
            
            // set the active team to the team that goes first this round
            self.activeTeamColor = self.firstTeamColor
        }
    }
    
    func nextTurn() {
        func discardEngineCardTrack(for teamColor: Team.Color) {
            var team: Team
            var track: EngineCardTrack
            
            switch teamColor {
            case .redBlue:
                team = self.redBlueTeam
                track = self.redBlueEngineCardTrack
            case .greenYellow:
                team = self.greenYellowTeam
                track = self.greenYellowEngineCardTrack
            }
            
            let discards = track.empty()
            for card in discards {
                if card.uuid != team.probeCard.uuid {
                    self.engineCardStack.discard(card)
                } else {
                    team.take(engineCard: team.probeCard)
                }
            }
        }
        
        func mulligan(_ team: Team) {
            self.activeTeam.stats.numMulligan += 1
            self.gameLog?.log("🏌️ \(team.emoji) can't make any naviation actions, taking a mulligan (discarding \(team.engineCards))")
            
            // discard all the engine cards in the hand (except the team-specific PROBE)
            for c in team.engineCards {
                if c.uuid != team.probeCard.uuid {
                    self.engineCardStack.discard(c)
                }
            }
            team.engineCards.removeAll()
            
            // reshuffle the engine card stack
            self.engineCardStack.shuffle()
            
            // redraw new engine cards
            for _ in 0..<GameConstants.NUM_ENGINE_CARDS_IN_HAND {
                let c = self.engineCardStack.draw()
                team.take(engineCard: c)
            }
            
            // add back the team-specific PROBE
            team.engineCards.insert(team.probeCard)
            
            self.gameLog?.log("🃏 drew new cards: \(team.engineCards)")
        }
        
        // ---
        
        // move to a new round
        self.roundNumber = self.roundNumber + 1
        
        // add resources to discovered planets
        for p in self.depotMap.discoveredPlanets {
            if self.resourceMap.resources(on: p).count < GameConstants.MAX_PLANET_RESOURCES {
                if let depot = self.depotMap.depot(on: p) {
                    var newResources = ResourceStack()
                    if depot.depotType.isCopperMine {
                        newResources.copper = 1
                    } else if depot.depotType.isHe3Mine {
                        newResources.he3 = 1
                    } else if depot.depotType.isNiodiumMine {
                        newResources.niodium = 1
                    }
                    self.resourceMap.addResources(newResources, to: p)
                }
            }
        }
        
        // clear out the players' engine tracks -- this method
        // ensures we return team PROBE cards to their hands
        // rather than discarding them to the discard pile
        discardEngineCardTrack(for: .redBlue)
        discardEngineCardTrack(for: .greenYellow)
        
        // return discarded engine cards to the pile
        self.engineCardStack.shuffle()
        
        // swap first team
        switch self.firstTeamColor {
        case .redBlue:
            self.firstTeamColor = .greenYellow
            self.activeTeamColor = .greenYellow
        case .greenYellow:
            self.firstTeamColor = .redBlue
            self.activeTeamColor = .redBlue
        }
        
        // make sure each player can make at least one navigation option
        if !self.redBlueTeam.hasValidNavigationOption {
            mulligan(self.redBlueTeam)
        }
        if !self.greenYellowTeam.hasValidNavigationOption {
            mulligan(self.greenYellowTeam)
        }
        
        // new turn
        self.gameLog?.log("\(self.activeTeam.emoji) team's turn")
        
        // move to the beginning of the next turn
        self.turnPhase = .start
    }
}

// MARK: Quamtum Events

extension EntanglionSPOE {
    func drawEventCard() -> QuantumEventCard {
        return self.eventCardStack.draw()
    }
    
    func performAbundance() {
        
    }
    
    func performAlchemist() {
        
    }
    
    func performBlackHole() {
        
    }
    
    func performColorBlindness() {
        
    }
    
    func performDefection() {
        
    }
    
    func performDisruptiveSabotage() {
        
    }
    
    func performHardBargain() {
        
    }
    
    func performHomingWarp() {
        
    }
    
    func performProsperity() {
        
    }
    
    func performQuantumBoost() {
        
    }
    
    func performQuantumInterference() {
        
    }
    
    func performQuantumNoise() {
        
    }
    
    func performQuantumTeleporter() {
        
    }
    
    func performRivalTransmogrification() {
        
    }
    
    func performShuttlecraft() {
        
    }
    
    func performSpy() {
        
    }
    
    func performTeleport() {
        
    }
    
    func performTheMechanic() {
        
    }
    
    func performTractorBeam() {
        
    }
    
    func performWormhole() {
        
    }
}

// MARK: NSCopying

extension EntanglionSPOE: NSCopying {
    func copy(with zone: NSZone? = nil) -> Any {
        return type(of:self).init(self)
    }
}

// MARK: GKGameModel

extension EntanglionSPOE: GKGameModel {
    var players: [GKGameModelPlayer]? {
        return [self.redBlueTeam, self.greenYellowTeam]
    }
    
    var activePlayer: GKGameModelPlayer? {
        return self.activeTeam as GKGameModelPlayer?
    }
    
    var activeTeam: Team {
        switch self.activeTeamColor {
        case .redBlue:
            return self.redBlueTeam
        case .greenYellow:
            return self.greenYellowTeam
        }
    }
    
    var activeEngineTrack: EngineCardTrack {
        switch self.activeTeamColor {
        case .redBlue:
            return self.redBlueEngineCardTrack
        case .greenYellow:
            return self.greenYellowEngineCardTrack
        }
    }
    
    var otherTeam: Team {
        switch self.activeTeamColor {
        case .redBlue:
            return self.greenYellowTeam
        case .greenYellow:
            return self.redBlueTeam
        }
    }
    
    var otherEngineTrack: EngineCardTrack {
        switch self.activeTeamColor {
        case .redBlue:
            return self.greenYellowEngineCardTrack
        case .greenYellow:
            return self.redBlueEngineCardTrack
        }
    }
    
    func setGameModel(_ gameModel: GKGameModel) {
        guard let gameModel = gameModel as? EntanglionSPOE else {
            fatalError("☠️ GKGameModel isn't of type EntanglionSPOE")
        }
        
        // no need to copy the dice, new dice have already been minted in init(_:)
        self.depotMap = gameModel.depotMap
        self.resourceMap = gameModel.resourceMap
        self.engineCardStack = gameModel.engineCardStack
        self.eventCardStack = gameModel.eventCardStack
        self.quantumDepot = gameModel.quantumDepot
        self.pirateOutpost = gameModel.pirateOutpost
        
        guard let redBlueTeamCopy = gameModel.redBlueTeam.copy() as? Team else {
            fatalError("☠️ could not copy() a Team")
        }
        guard let greenYellowTeamCopy = gameModel.greenYellowTeam.copy() as? Team else {
            fatalError("☠️ could not copy() a Team")
        }
        
        self.redBlueTeam = redBlueTeamCopy
        self.greenYellowTeam = greenYellowTeamCopy
        
        guard let redBlueEngineCardTrackCopy = gameModel.redBlueEngineCardTrack.copy() as? EngineCardTrack else {
            fatalError("☠️ could not copy() an EngineCardTrack")
        }
        guard let greenYellowEngineCardTrackCopy = gameModel.greenYellowEngineCardTrack.copy() as? EngineCardTrack else {
            fatalError("☠️ could not copy() an EngineCardTrack")
        }
        
        self.redBlueEngineCardTrack = redBlueEngineCardTrackCopy
        self.greenYellowEngineCardTrack = greenYellowEngineCardTrackCopy
        
        self.roundNumber = gameModel.roundNumber
        self.activeTeamColor = gameModel.activeTeamColor
        self.firstTeamColor = gameModel.firstTeamColor
        self.turnPhase = gameModel.turnPhase
        self.turnActions = gameModel.turnActions
        
        self.stats = gameModel.stats
        self.gameLog = ConsoleEventLogger() // don't copy the console log
    }
    
    func gameModelUpdates(for player: GKGameModelPlayer) -> [GKGameModelUpdate]? {
        
        func generateStartTurns() -> [Turn] {
            var turns: [Turn] = []
            
            // may EVENTCARD
            turns.append(contentsOf: generateEventCardTurns())
            
            // may PASS
            turns.append(Turn(.pass))
            
            return turns
        }
        
        func generateNavigateTurns() -> [Turn] {
            var turns: [Turn] = []
            
            // may NAVIGATE on either ship as long as the engine card track isn't full
            if !self.activeEngineTrack.isFull {
                // figure out where the ships are supposed to be given what's currently in
                // the engine track
                let (shipOnePlanet, shipTwoPlanet, _) = self.activeTeam.simulateNavigation(given: self.activeEngineTrack)
                
                // only consider turns for one of each different card types in our hand
                // no need to generate redundant turns if we're holding, e.g., multiple H cards
                var usedCardTypes: Set<EngineCard.CardType> = []
                for card in self.activeTeam.engineCards {
                    if !usedCardTypes.contains(card.cardType) {
                        // only consider the PROBE for shipOne since its redundant to consider it for shipTwo (it has the same effect)
                        if case .probe = card.cardType {
                            turns.append(Turn(.navigate(card, self.activeTeam.shipOne)))
                        } else {
                            if shipOnePlanet.isValidTransition(via: card, onShipColor: self.activeTeam.shipOne.color, withOtherShipOn: shipTwoPlanet) {
                                turns.append(Turn(.navigate(card, self.activeTeam.shipOne)))
                            }
                            
                            if shipTwoPlanet.isValidTransition(via: card, onShipColor: self.activeTeam.shipTwo.color, withOtherShipOn: shipOnePlanet) {
                                turns.append(Turn(.navigate(card, self.activeTeam.shipTwo)))
                            }
                        }
                        
                        usedCardTypes.insert(card.cardType)
                    }
                }
            }
            
            // may EVENTCARD
            turns.append(contentsOf: generateEventCardTurns())
            
            // may PASS
            turns.append(Turn(.pass))
            
            return turns
        }
        
        func generateResolveTurns() -> [Turn] {
            var turns: [Turn] = []
            
            // may RESOLVE if there is something left to resolve
            if self.activeEngineTrack.hasNext {
                turns.append(Turn(.resolve(self.activeEngineTrack)))
            } else {
                // may PASS otherwise
                turns.append(Turn(.pass))
            }
            
            // may EVENTCARD
            allTurns.append(contentsOf: generateEventCardTurns())
            
            return turns
        }
        
        func generateActionTurns() -> [Turn] {
            var turns: [Turn] = []
            
            // may DISCOVER if on an undiscovered planet
            if self.activeTeam.isInEntanglion {
                let planet = self.activeTeam.currentPlanets.0
                if !self.depotMap.isDiscovered(planet) {
                    turns.append(Turn(.discover(planet)))
                }
            }
            
            // may MINE if on a planet that has resources and
            // they can be taken on board
            if self.resourceMap.resources(on: self.activeTeam.shipOne.currentPlanet).count > 0 && self.activeTeam.resources.count < self.activeTeam.resourceLimit {
                turns.append(Turn(.mine(self.activeTeam.shipOne.currentPlanet)))
            }
            
            // consider both ships if they are on different planets
            if self.activeTeam.shipTwo.currentPlanet != self.activeTeam.shipOne.currentPlanet {
                if self.resourceMap.resources(on: self.activeTeam.shipTwo.currentPlanet).count > 0 && self.activeTeam.resources.count < self.activeTeam.resourceLimit {
                    turns.append(Turn(.mine(self.activeTeam.shipTwo.currentPlanet)))
                }
            }
            
            // may HIRE if at a pirate depot and can afford to hire
            if self.activeTeam.isInEntanglion {
                let planet = self.activeTeam.currentPlanets.0
                if self.depotMap.isDiscovered(planet) {
                    if let depot = self.depotMap.depot(on: planet) {
                        if depot.depotType.isPirateOutpost && self.activeTeam.canHirePirate {
                            var pirateList: Set<PirateCard> = []
                            switch depot.depotType {
                            case .outpostAlpha:
                                pirateList = self.pirateOutpost.alphaPirates
                            case .outpostOmega:
                                pirateList = self.pirateOutpost.omegaPirates
                            default:
                                break
                            }
                            
                            for p in pirateList {
                                turns.append(Turn(.hire(p)))
                            }
                        }
                    }
                }
            }
            
            // may BUY if at the quantum depot
            let quantumDepotPlanet = self.depotMap.location(of: .quantumDepot)
            if self.activeTeam.shipOne.currentPlanet == quantumDepotPlanet || self.activeTeam.shipTwo.currentPlanet == quantumDepotPlanet {
                for c in self.quantumDepot.quantumComponents {
                    // can only buy the components we can afford
                    if self.activeTeam.resources.satisfies(cost: c.resourceCost) {
                        turns.append(Turn(.buy(c)))
                    }
                }
            }
            
            // may PASS -- only if there are no other actions available,
            // so we force the AI to do something even if scoring
            // looks like PASS is okay…
            if turns.count == 0 {
                turns.append(Turn(.pass))
            }
            
            return turns
        }
        
        // TODO this likely needs to pay attention to what the cards actually are
        func generateEventCardTurns() -> [Turn] {
            var turns: [Turn] = []
            
            var usedEventTypes: Set<QuantumEventCard.CardType> = []
            
            for card in self.activeTeam.eventCards {
                // no need to generate redundant turns if we're holding multiple of the same cardType
                if !usedEventTypes.contains(card.cardType) {
                    turns.append(Turn(.eventCard(card)))
                    usedEventTypes.insert(card.cardType)
                }
            }
            
            return turns
        }
        
        // ---
        
        // if the team in question is not the current player, return nil
        if self.activeTeam.playerId != player.playerId {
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
            allTurns.append(contentsOf: generateStartTurns())
        
        case .navigate:
            allTurns.append(contentsOf: generateNavigateTurns())
            
        case .resolve:
            allTurns.append(contentsOf: generateResolveTurns())
        
        case .preAction:
            // may EVENTCARD
            allTurns.append(contentsOf: generateEventCardTurns())
            
            // may PASS
            allTurns.append(Turn(.pass))
        
        case .action:
            allTurns.append(contentsOf: generateActionTurns())
            
        case .cleanup:
            // may EVENTCARD
            allTurns.append(contentsOf: generateEventCardTurns())
            
            // may PASS
            allTurns.append(Turn(.pass))
        }
        
//        self.gameLog?.log("🪄 possible moves: \(allTurns)")
        
        // keep track of stats on how many moves are available at each phase of the turn
//        self.stats.recordAvailableMoves(n: allTurns.count, for: self.turnPhase)
        
        return allTurns
    }
    
    func apply(_ gameModelUpdate: GKGameModelUpdate) {
        guard let turn = gameModelUpdate as? Turn else {
            fatalError("☠️ attempted to apply GKGameModelUpdate that isn't a Turn")
        }
        
        // make sure the action is valid for the current phase of the turn
        if !turn.action.isValid(for: self.turnPhase) {
            fatalError("☠️ attempted to apply an invalid TurnAction \(turn.action) in turn phase \(self.turnPhase)")
        }
        
        // perform the action
        self.performTurnAction(turn.action)
        
        // save some stats
        self.stats.gameEndTime = DispatchTime.now()
        self.stats.roundNumber = self.roundNumber
        self.activeTeam.stats.quantumPower = self.activeTeam.quantumPower
        self.activeTeam.stats.quantumComponents = self.activeTeam.quantumComponents
        self.activeTeam.stats.pirates = self.activeTeam.pirateCards
        
        // this is a little wonky but we need to keep track
        // of stats inside the Team class because stuff
        // happens in there too… but we also need those stats
        // visible within our GameStatistics, so we copy them out
        switch self.activeTeam.color {
        case .redBlue:
            self.stats.rbStats = self.activeTeam.stats
        case .greenYellow:
            self.stats.gyStats = self.activeTeam.stats
        }
        
        // swap the active team?
        let swapped = self.swapActiveTeamIfNeeded()
        
        // move to the next phase of the turn (if play didn't swap)
        if !swapped {
            self.transitionToNextTurnPhaseIfNeeded()
        }
    }
    
    func isWin(for player: GKGameModelPlayer) -> Bool {
        switch GameConstants.WIN_CONDITION {
        case .rounds:
            return isWin_FixedRounds(for: player)
        case .quantumPower:
            return isWin_QP(for: player)
        }
    }
    
    func isLoss(for player: GKGameModelPlayer) -> Bool {
        switch GameConstants.WIN_CONDITION {
        case .rounds:
            return isLoss_FixedRounds(for: player)
        case .quantumPower:
            return isLoss_QP(for: player)
        }
    }
    
    func isFinished() -> Bool {
        switch GameConstants.WIN_CONDITION {
        case .rounds:
            return isFinished_FixedRounds()
        case .quantumPower:
            return isFinished_QP()
        }
    }
    
    // these methods are used to end the game after a fixed number of rounds
    func isWin_FixedRounds(for player: GKGameModelPlayer) -> Bool {
        // it's a win when six rounds have been played and player has the higher score
        guard let team = player as? Team else {
            fatalError("☠️ could not cast GKGameModelPlayer as a Team")
        }

        // must have completed N rounds
        if self.roundNumber <= GameConstants.NUM_ROUNDS {
            return false
        }

        var otherTeam: Team
        switch team.color {
        case .redBlue:
            otherTeam = self.greenYellowTeam
        case .greenYellow:
            otherTeam = self.redBlueTeam
        }

        return team.quantumPower > otherTeam.quantumPower
    }

    func isLoss_FixedRounds(for player: GKGameModelPlayer) -> Bool {
        // it's a loss when six rounds have been played and player has the higher score
        guard let team = player as? Team else {
            fatalError("☠️ could not cast GKGameModelPlayer as a Team")
        }

        // must have completed N rounds
        if self.roundNumber <= GameConstants.NUM_ROUNDS {
            return false
        }

        var otherTeam: Team
        switch team.color {
        case .redBlue:
            otherTeam = self.greenYellowTeam
        case .greenYellow:
            otherTeam = self.redBlueTeam
        }

        return team.quantumPower < otherTeam.quantumPower
    }

    func isFinished_FixedRounds() -> Bool {
        return self.roundNumber > GameConstants.NUM_ROUNDS
    }
    
    // these methods are used to end the game at a certain level of quantum power
    
    func isWin_QP(for player: GKGameModelPlayer) -> Bool {
        // it's a win when six rounds have been played and player has the higher score
        guard let team = player as? Team else {
            fatalError("☠️ could not cast GKGameModelPlayer as a Team")
        }
        
        return team.quantumPower >= GameConstants.QUANTUM_POWER_FOR_WIN
    }
    
    func isLoss_QP(for player: GKGameModelPlayer) -> Bool {
        // it's a loss when six rounds have been played and player has the higher score
        guard let team = player as? Team else {
            fatalError("☠️ could not cast GKGameModelPlayer as a Team")
        }
        
        var otherTeam: Team
        switch team.color {
        case .redBlue:
            otherTeam = self.greenYellowTeam
        case .greenYellow:
            otherTeam = self.redBlueTeam
        }
        
        return otherTeam.quantumPower >= GameConstants.QUANTUM_POWER_FOR_WIN
    }
    
    func isFinished_QP() -> Bool {
        return self.redBlueTeam.quantumPower >= GameConstants.QUANTUM_POWER_FOR_WIN ||
        self.greenYellowTeam.quantumPower >= GameConstants.QUANTUM_POWER_FOR_WIN
    }
    
    func score(for player: GKGameModelPlayer) -> Int {
//        return self.scoreNaive(for: player)
        return self.scoreV1(for: player)
    }
    
    func scoreNaive(for player: GKGameModelPlayer) -> Int {
        guard let team = player as? Team else {
            fatalError("☠️ could not cast GKGameModelPlayer as a Team")
        }
        
        // this is very naive and won't help the AI figure out what to do
        return team.quantumPower
    }
    
    func scoreV1(for player: GKGameModelPlayer) -> Int {
        // bias winning states
        if self.isWin(for: player) {
            return GKGameModelMaxScore
        }
        
        var score: Int = 0
        
        guard let team = player as? Team else {
            fatalError("☠️ could not cast GKGameModelPlayer as a Team")
        }
        let otherTeam: Team = (team.color == .redBlue) ? self.greenYellowTeam : self.redBlueTeam
        
        // if we're in the navigate phase, our location needs to be computed
        // based on what we have in the engine track
        // if we're in any other phase, our location is where we actually are
        var shipOnePlanet = team.shipOne.currentPlanet
        var shipTwoPlanet = team.shipTwo.currentPlanet
        var playedEngineCards: Int = 0
        
        if self.turnPhase == .navigate {
            switch team.color {
            case .redBlue:
                (shipOnePlanet, shipTwoPlanet, n) = team.simulateNavigation(given: self.redBlueEngineCardTrack)
            case .greenYellow:
                (shipOnePlanet, shipTwoPlanet, n) = team.simulateNavigation(given: self.greenYellowEngineCardTrack)
            }
            
            playedEngineCards = playedEngineCards + n
        }
        
        // are we in a position to do any of these things?
        
        // be pre-entanglion
        let isPreEntanglion = (shipOnePlanet.galaxy == .centarious && shipTwoPlanet.galaxy == .superious) || (shipOnePlanet.galaxy == .superious && shipTwoPlanet.galaxy == .centarious)
        
        // be in entanglion
        let isInEntanglion = shipOnePlanet.galaxy == .entanglion
        
        // afford a quantum component
        let canAffordAnyQuantumComponent = self.quantumDepot.quantumComponents.map { team.resources.satisfies(cost: $0.resourceCost) }.reduce(false) { $0 || $1 }
        
        // purchase a quantum component
        let quantumDepot = self.depotMap.location(of: .quantumDepot)
        let canPurchaseQuantumComponent = canAffordAnyQuantumComponent && ((shipOnePlanet == quantumDepot) || (shipTwoPlanet == quantumDepot))
        
        // afford a pirate
        let canAffordPirate = team.resources.count >= GameConstants.HIRE_PIRATE_COST
        
        // hire a pirate
        let outpostAlpha = self.depotMap.location(of: .outpostAlpha)
        let outpostOmega = self.depotMap.location(of: .outpostOmega)
        let canHirePirate = canAffordPirate && ((shipOnePlanet == outpostAlpha) || (shipOnePlanet == outpostOmega) || (shipTwoPlanet == outpostAlpha) || (shipTwoPlanet == outpostOmega))
        
        // mine some resources
        let canMineResources = self.resourceMap.resources(on: shipOnePlanet).count > 0
        
        // discover an undiscovered planet
        let canDiscoverPlanet = isInEntanglion && !self.depotMap.isDiscovered(shipOnePlanet)
        
        // encounter the other team
        let canEncounter = isInEntanglion && shipOnePlanet == otherTeam.shipOne.currentPlanet
        
        // score it up
        
        // have quantum power (max = 80_000)
        score += 10_000 * team.quantumPower
//        print("score1: \(score)")
        
        // be able to purchase a quantum component
        score += 1_000 * (canPurchaseQuantumComponent ? 1 : 0)
//        print("score2: \(score)")
        
        // have pirates (max = 15_000)
        score += 5_000 * team.pirateCards.count
//        print("score3: \(score)")
        
        // be able to hire a pirate
        score += 1_000 * (canHirePirate ? 1 : 0)
//        print("score4: \(score)")
        
        // be able to afford a quantum component
        score += 800 * (canAffordAnyQuantumComponent ? 1 : 0)
//        print("score5: \(score)")
        
        // afford a pirate
        score += 600 * (canAffordPirate ? 1 : 0)
//        print("score6: \(score)")
        
        // have resources
        score += 500 * team.resources.count
//        print("score7: \(score)")
        
        // be able to mine some resources
        score += 500 * (canMineResources ? 1 : 0)
//        print("score8: \(score)")
        
        // discover an undiscovered planet
        score += 400 * (canDiscoverPlanet ? 1 : 0)
//        print("score9: \(score)")
        
        // encounter the other team
        score += 100 * (team.quantumPower - otherTeam.quantumPower) * (canEncounter ? 1 : 0)
//        print("scoreA: \(score)")
        
        // be in entanglion
        score += 300 * (isInEntanglion ? 1 : 0)
//        print("scoreB: \(score)")
        
        // have quantum event cards
        score += 100 * team.eventCards.count
//        print("scoreC: \(score)")
        
        // be pre-entanglion
        score += 100 * (isPreEntanglion ? 1 : 0)
//        print("scoreD: \(score)")
        
        // play navigation cards (max = 120)
        if self.turnPhase == .navigate {
            score += 20 * playedEngineCards
        }
        
//        print("scoreE: \(score)")
        
        return score
    }
}
