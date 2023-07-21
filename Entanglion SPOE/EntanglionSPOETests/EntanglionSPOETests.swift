//
//  EntanglionSPOETests.swift
//  EntanglionSPOETests
//
//  Created by Justin Weisz on 7/8/23.
//

import XCTest

// MARK: EngineCardTrack tests

final class EngineCardTrackTests: XCTestCase {
    var track: EngineCardTrack = EngineCardTrack()
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        track = EngineCardTrack(withMaxSlots: 6)
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testZeroCard() throws {
        XCTAssertFalse(self.track.hasNext)
        XCTAssertFalse(self.track.isFull)
    }
    
    func testOneCard() throws {
        let card = EngineCard(.cnot)
        track.play(card: card, oriented: .top)
        XCTAssertTrue(self.track.hasNext)
        XCTAssertFalse(self.track.isFull)
    }
    
    func testFillCards() throws {
        for _ in 0...self.track.numSlots - 1 {
            let card = EngineCard(.h)
            track.play(card: card, oriented: .bottom)
        }
        
        XCTAssertTrue(self.track.hasNext)
        XCTAssertTrue(self.track.isFull)
    }
    
    func testOverfillCards() throws {
        for _ in 0...self.track.numSlots + 1 {
            let card = EngineCard(.swap)
            track.play(card: card, oriented: .bottom)
        }
        
        XCTAssertTrue(self.track.hasNext)
        XCTAssertTrue(self.track.isFull)
    }
    
    func testFillAndNext() throws {
        for _ in 0...self.track.numSlots - 1 {
            let card = EngineCard(.h)
            track.play(card: card, oriented: .bottom)
        }
        for _ in 0...self.track.numSlots - 1 {
            let _ = track.next()
        }
        XCTAssertFalse(track.hasNext)
    }
    
    func testFillAndEmpty() throws {
        for _ in 0...self.track.numSlots - 1 {
            let card = EngineCard(.h)
            track.play(card: card, oriented: .bottom)
        }
        let cards = track.empty()
        XCTAssert(cards.count == self.track.numSlots)
        XCTAssertFalse(track.hasNext)
    }
    
    func testVisibility() throws {
        let card = EngineCard(.h)
        track.play(card: card, oriented: .top)
        XCTAssertEqual(track.description, "[ |H| ] [ ] [ ] [ ] [ ] [ ]")
    }
}

// MARK: - Game mechanics

final class GameMechanicsTests: XCTestCase {
    var game = EntanglionSPOE()
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        game = EntanglionSPOE()
        
        // hard code a few things
        game.activeTeamColor = .redBlue
        
        game.redBlueTeam.shipOne.currentPlanet = .centariousZero
        game.redBlueTeam.shipTwo.currentPlanet = .centariousZero
        game.redBlueTeam.engineCards = [EngineCard(.h), EngineCard(.h), EngineCard(.x), game.redBlueTeam.probeCard]
        
        game.greenYellowTeam.shipOne.currentPlanet = .centariousOne
        game.greenYellowTeam.shipTwo.currentPlanet = .centariousOne
        game.greenYellowTeam.engineCards = [EngineCard(.h), EngineCard(.h), EngineCard(.x), game.greenYellowTeam.probeCard]
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testCreateGame() throws {
        // game starts at round 1
        XCTAssert(game.roundNumber == 1)
        
        // we hard-coded red-blue starts first
        XCTAssertEqual(game.activeTeam, game.redBlueTeam)
        
        // game begins in the start phase
        XCTAssertTrue(game.turnPhase == .start)
    }
    
    func testNavigateAndResolve() throws {
        // pass the start phase
        game.performTurnAction(.pass)
        XCTAssertTrue(game.swapActiveTeamIfNeeded())
        game.performTurnAction(.pass)
        
        // transition to navigate
        game.transitionToNextTurnPhaseIfNeeded()
        XCTAssertTrue(game.turnPhase == .navigate)
        
        // do some navigation -- first team
        // H -> H -> X
        for c in game.activeTeam.engineCards.sorted(by: { $0.description < $1.description }) {
            game.performTurnAction(.navigate(c, game.activeTeam.shipOne))
        }
        game.performTurnAction(.pass)
        
        // swap active team
        XCTAssertTrue(game.swapActiveTeamIfNeeded())
        
        // do some navigation -- second team
        // H -> H -> X
        for c in game.activeTeam.engineCards.sorted(by: { $0.description < $1.description }) {
            game.performTurnAction(.navigate(c, game.activeTeam.shipOne))
        }
        game.performTurnAction(.pass)
        
        // navigation is finished, move to resolve
        game.transitionToNextTurnPhaseIfNeeded()
        
        // did we land at resolve?
        XCTAssertTrue(game.turnPhase == .resolve)
        
        // resolve first team
        game.performTurnAction(.resolve(game.activeEngineTrack))
        XCTAssertTrue(game.swapActiveTeamIfNeeded())
        game.performTurnAction(.resolve(game.activeEngineTrack))
        
        // make sure the ships are in the right place
        XCTAssertTrue(game.redBlueTeam.shipOne.currentPlanet == .superiousPlus)
        XCTAssertTrue(game.redBlueTeam.shipTwo.currentPlanet == .centariousZero)
        XCTAssertTrue(game.greenYellowTeam.shipOne.currentPlanet == .superiousMinus)
        XCTAssertTrue(game.greenYellowTeam.shipTwo.currentPlanet == .centariousOne)
    }
    
    func testCopyState() throws {
        func copyAndAssert(_ game: EntanglionSPOE) throws {
            guard let gameCopy = game.copy() as? EntanglionSPOE else {
                XCTFail("could not create a copy of the game")
                return
            }
            
            // no quantum components should have been bought
            XCTAssertTrue(game.redBlueTeam.quantumComponents.count == 0)
            XCTAssertTrue(game.greenYellowTeam.quantumComponents.count == 0)
            XCTAssertTrue(gameCopy.redBlueTeam.quantumComponents.count == 0)
            XCTAssertTrue(gameCopy.greenYellowTeam.quantumComponents.count == 0)
            
            // no resources should have been acquired
            XCTAssertTrue(game.redBlueTeam.resources.count == 0)
            XCTAssertTrue(game.greenYellowTeam.resources.count == 0)
            XCTAssertTrue(gameCopy.redBlueTeam.resources.count == 0)
            XCTAssertTrue(gameCopy.greenYellowTeam.resources.count == 0)
            
            // everyone should have at least 3 engine cards
            XCTAssertTrue(game.redBlueTeam.engineCards.count >= 3)
            XCTAssertTrue(game.greenYellowTeam.engineCards.count >= 3)
            XCTAssertTrue(gameCopy.redBlueTeam.engineCards.count >= 3)
            XCTAssertTrue(gameCopy.greenYellowTeam.engineCards.count >= 3)
        }
        
        // set up some game state
        game.performTurnAction(.pass)
        XCTAssertTrue(game.swapActiveTeamIfNeeded())
        game.performTurnAction(.pass)
        game.transitionToNextTurnPhaseIfNeeded()
        XCTAssertTrue(game.turnPhase == .navigate)
        
        // start of navigate phase
        try copyAndAssert(game)
        
        // try a single navigate action
        guard let c = game.activeTeam.engineCards.first else {
            XCTFail("could not get an engine card")
            return
        }
        
        game.performTurnAction(.navigate(c, game.activeTeam.shipOne))
        
        // now copy again
        try copyAndAssert(game)
        
        // flip the player
        XCTAssertTrue(game.swapActiveTeamIfNeeded())
        
        // try another navigate action
        guard let c = game.activeTeam.engineCards.first else {
            XCTFail("could not get an engine card")
            return
        }
        
        game.performTurnAction(.navigate(c, game.activeTeam.shipOne))
        
        // now copy again
        try copyAndAssert(game)
    }
}

// MARK: - PirateOutpost tests

final class PirateOutpostTests: XCTestCase {
    var outpost: PirateOutpost = PirateOutpost()
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        outpost = PirateOutpost()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testCreateOutpost() {
        XCTAssertTrue(outpost.pirates(at: .outpostAlpha).count == GameConstants.NUM_PIRATES_PER_OUTPOST)
        XCTAssertTrue(outpost.pirates(at: .outpostOmega).count == GameConstants.NUM_PIRATES_PER_OUTPOST)
        XCTAssertTrue(outpost.pirates(at: .copperMineAlpha).count == 0)
    }
    
    func testDisembark() throws {
        guard let pirate = outpost.alphaPirates.first else {
            XCTFail("Could not retrieve the first alphaPirate")
            return
        }
        
        let disembarkedPirate = outpost.disembark(pirate)
        XCTAssertEqual(pirate, disembarkedPirate)
        XCTAssertTrue(outpost.alphaPirates.count == GameConstants.NUM_PIRATES_PER_OUTPOST - 1)
        XCTAssertTrue(outpost.omegaPirates.count == GameConstants.NUM_PIRATES_PER_OUTPOST)
    }
    
    func testDisembarkFromAlpha() throws {
        guard let pirate = outpost.alphaPirates.first else {
            XCTFail("Could not retrieve the first alphaPirate")
            return
        }
        
        let disembarkedPirate = outpost.disembark(pirate, from: .outpostAlpha)
        XCTAssertEqual(pirate, disembarkedPirate)
        XCTAssertTrue(outpost.alphaPirates.count == GameConstants.NUM_PIRATES_PER_OUTPOST - 1)
        XCTAssertTrue(outpost.omegaPirates.count == GameConstants.NUM_PIRATES_PER_OUTPOST)
    }
    
    func testDisembarkFromWrongOutpost() throws {
        guard let pirate = outpost.alphaPirates.first else {
            XCTFail("Could not retrieve the first alphaPirate")
            return
        }
        
        let disembarkedPirate = outpost.disembark(pirate, from: .outpostOmega)
        XCTAssertNil(disembarkedPirate)
        XCTAssertTrue(outpost.alphaPirates.count == GameConstants.NUM_PIRATES_PER_OUTPOST)
        XCTAssertTrue(outpost.omegaPirates.count == GameConstants.NUM_PIRATES_PER_OUTPOST)
    }
}

// MARK: - PlanetaryDepotMap tests

final class PlanetaryDepotMapTests: XCTestCase {
    var map: PlanetaryDepotMap = PlanetaryDepotMap()
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        map = PlanetaryDepotMap()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testNothingDiscovered() throws {
        XCTAssertTrue(map.discoveredPlanets.count == 0)
    }
    
    func testDiscover() throws {
        XCTAssertFalse(map.isDiscovered(.entanglionOmegaOne))
        let _ = map.discover(.entanglionOmegaOne)
        XCTAssertTrue(map.isDiscovered(.entanglionOmegaOne))
    }
    
    func testQuantumDepotPlacement() throws {
        let planet = map.location(of: .quantumDepot)
        XCTAssertTrue(planet == .superiousPlus || planet == .superiousMinus)
    }
    
    func testCentariousEmpty() throws {
        XCTAssertNil(map.depot(on: .centariousZero))
        XCTAssertNil(map.depot(on: .centariousOne))
    }
}

// MARK: - PlanetaryResourceMap tests

final class PlanetaryResourceMapTests: XCTestCase {
    var map: PlanetaryResourceMap = PlanetaryResourceMap()
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        map = PlanetaryResourceMap()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testEmptyResources() throws {
        let resources = map.resources(on: .entanglionPhiPlus)
        XCTAssertEqual(resources.copper, 0)
        XCTAssertEqual(resources.he3, 0)
        XCTAssertEqual(resources.niodium, 0)
    }
    
    func testAddResources() throws {
        let resources = ResourceStack(copper: 1, he3: 2, niodium: 3)
        map.addResources(resources, to: .entanglionPhiPlus)
        XCTAssertEqual(resources, map.resources(on: .entanglionPhiPlus))
    }
    
    func testUpdateResources() throws {
        let a = ResourceStack(copper: 1, he3: 2, niodium: 3)
        let b = ResourceStack(copper: 0, he3: 1, niodium: 0)
        map.addResources(a, to: .entanglionPhiPlus)
        map.updateResources(on: .entanglionPhiPlus, to: b)
        XCTAssertEqual(b, map.resources(on: .entanglionPhiPlus))
    }
}

// MARK: - QuantumDepot tests

final class QuantumDepotTests: XCTestCase {
    var depot: QuantumDepot = QuantumDepot()
    
    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
        depot = QuantumDepot()
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testPurchaseAndRefund() throws {
        guard let c = depot.quantumComponents.first else {
            XCTFail("could not retrieve the first quantum component")
            return
        }
        
        depot.purchase(c)
        XCTAssertFalse(depot.quantumComponents.contains(c))
        
        depot.refund(c)
        XCTAssertTrue(depot.quantumComponents.contains(c))
    }
    
    func testPurchasableComponents() throws {
        // nothing
        XCTAssertTrue(depot.purchasableComponents(given: ResourceStack()).count == 0)
        
        // physical qubits
        XCTAssertTrue(depot.purchasableComponents(given: GameConstants.QC_PHYSICAL_QUBITS_COST).count == 1)
        
        // everything
        XCTAssertTrue(depot.purchasableComponents(given: ResourceStack(copper: 6, he3: 6, niodium: 6)).count == depot.quantumComponents.count)
    }
}

// MARK: - ResourceStack tests

final class ResourceStackTests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }
    
    func testResourceAdd1() {
        let lhs = ResourceStack(copper: 3, he3: 1, niodium: 2)
        let rhs = ResourceStack(copper: 1, he3: 2, niodium: 4)
        let sum = lhs + rhs
        XCTAssertTrue(sum.copper == 4)
        XCTAssertTrue(sum.he3 == 3)
        XCTAssertTrue(sum.niodium == 6)
    }
    
    func testResourceAdd2() {
        let lhs = ResourceStack(copper: -3, he3: -1, niodium: -2)
        let rhs = ResourceStack(copper: 1, he3: 2, niodium: 4)
        let sum = lhs + rhs
        XCTAssertTrue(sum.copper == 0)
        XCTAssertTrue(sum.he3 == 1)
        XCTAssertTrue(sum.niodium == 2)
    }
    
    func testResourceSaturatingReceive1() {
        var lhs = ResourceStack(copper: 1, he3: 1, niodium: 1)
        let rhs = ResourceStack(copper: 2, he3: 2, niodium: 4)
        let remainder = lhs.saturatingReceive(amount: rhs, toLimit: 6, withResourcePriorities: [.copper, .niodium, .he3])
        XCTAssertTrue(lhs.copper == 3)
        XCTAssertTrue(lhs.he3 == 1)
        XCTAssertTrue(lhs.niodium == 2)
        XCTAssertTrue(remainder.copper == 0)
        XCTAssertTrue(remainder.he3 == 2)
        XCTAssertTrue(remainder.niodium == 3)
    }
    
    func testResourceSaturatingReceive2() {
        var lhs = ResourceStack(copper: 0, he3: 0, niodium: 0)
        let rhs = ResourceStack(copper: 6, he3: 6, niodium: 6)
        let remainder = lhs.saturatingReceive(amount: rhs, toLimit: 6, withResourcePriorities: [.niodium, .copper, .he3])
        XCTAssertTrue(lhs.copper == 0)
        XCTAssertTrue(lhs.he3 == 0)
        XCTAssertTrue(lhs.niodium == 6)
        XCTAssertTrue(remainder.copper == 6)
        XCTAssertTrue(remainder.he3 == 6)
        XCTAssertTrue(remainder.niodium == 0)
    }
    
    func testResourceSaturatingReceive3() {
        var lhs = ResourceStack(copper: 0, he3: 0, niodium: 0)
        let rhs = ResourceStack(copper: 1, he3: 2, niodium: 2)
        let remainder = lhs.saturatingReceive(amount: rhs, toLimit: 6, withResourcePriorities: [.he3, .copper, .niodium])
        XCTAssertTrue(lhs.copper == 1)
        XCTAssertTrue(lhs.he3 == 2)
        XCTAssertTrue(lhs.niodium == 2)
        XCTAssertTrue(remainder.copper == 0)
        XCTAssertTrue(remainder.he3 == 0)
        XCTAssertTrue(remainder.niodium == 0)
    }
    
    func testResourceSub1() {
        let lhs = ResourceStack(copper: 1, he3: 2, niodium: 3)
        let rhs = ResourceStack(copper: 2, he3: 4, niodium: 4)
        let sub = rhs - lhs
        XCTAssertTrue(sub.copper == 1)
        XCTAssertTrue(sub.he3 == 2)
        XCTAssertTrue(sub.niodium == 1)
    }
    
    func testResourceSub2() {
        let lhs = ResourceStack(copper: 4, he3: 8, niodium: 2)
        let rhs = ResourceStack(copper: 2, he3: 4, niodium: 4)
        let sub = rhs - lhs
        XCTAssertTrue(sub.copper == 0)
        XCTAssertTrue(sub.he3 == 0)
        XCTAssertTrue(sub.niodium == 2)
    }
    
    func testResourceSatisfiesYes() {
        let have = ResourceStack(copper: 0, he3: 2, niodium: 1)
        let need = ResourceStack(copper: 0, he3: 1, niodium: 1)
        XCTAssertTrue(have.satisfies(cost: need))
    }
    
    func testResourceSatisfiesNo() {
        let have = ResourceStack(copper: 0, he3: 2, niodium: 1)
        let need = ResourceStack(copper: 1, he3: 0, niodium: 1)
        XCTAssertFalse(have.satisfies(cost: need))
    }
}

