//
//  EntanglionStatistics.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

// MARK: TeamStatistics

struct TeamStatistics {
    // team
    var team: String
    
    // these are captured at the end of the game
    var quantumPower: Int = 0
    var quantumComponents: Set<QuantumComponent> = []
    var pirates: Set<PirateCard> = []
    
    // these are tracked as they happen
    
    // planets & resources
    var planetsVisited: Set<Planet> = []
    var resourcesMined = ResourceStack()
    var resourcesAcquired = ResourceStack()
    
    // turn actions
    var numNavigate: Int = 0
    var numResolve: Int = 0
    var numDiscover: Int = 0
    var numMine: Int = 0
    var numHire: Int = 0
    var numBuy: Int = 0
    var numEventCard: Int = 0
    
    // mechanics
    var numEncounters: Int = 0
    var numEncountersWon: Int = 0
    var numAbortedResolve: Int = 0
    var numIneffectiveProbe: Int = 0
    var numTeamProbe: Int = 0
    var numEventCardDrawn: Int = 0
    var numMulligan: Int = 0
}

extension TeamStatistics: CustomStringConvertible {
    var description: String {
        return """
        Team \(self.team)
        
        ⚡️ Quantum
                Quantum Power: \(self.quantumPower)
            Quant. Components: \(self.quantumComponents.count) \(self.quantumComponents)
        🏴‍☠️ Pirates
                      Pirates: \(self.pirates.count) \(self.pirates)
        🪐 Planets & Resources
              Planets Visited: \(self.planetsVisited.count) \(self.planetsVisited)
              Resources Mined: \(self.resourcesMined.count) \(self.resourcesMined)
           Resources Acquired: \(self.resourcesAcquired.count) \(self.resourcesAcquired)
        🏁 Turn Actions
                  🚀 Navigate: \(self.numNavigate) [avg \(self.numNavigate / GameConstants.NUM_ROUNDS) per round]
                   👉 Resolve: \(self.numResolve) [avg \(self.numResolve / GameConstants.NUM_ROUNDS) per round]
                  🪐 Discover: \(self.numDiscover)
                      ⛏️ Mine: \(self.numMine)
                      🏴‍☠️ Hire: \(self.numHire)
                       💰 Buy: \(self.numBuy)
                🃏 Event Card: \(self.numEventCard)
        👾 Encounters
                   Encounters: \(self.numEncounters)
               Encounters Won: \(self.numEncountersWon)
        👩‍🔧 Mechanics
            Event Cards Drawn: \(self.numEventCardDrawn)
             Aborted Resolves: \(self.numAbortedResolve)
           Ineffective PROBEs: \(self.numIneffectiveProbe)
         Team-specific PROBEs: \(self.numTeamProbe)
                    Mulligans: \(self.numMulligan)
        
        """
    }
}

// MARK: - GameStatistics

struct GameStatistics {
    // overall stats
    var winner: Team?
    
    // time
    var gameStartTime: DispatchTime = DispatchTime.now()
    var gameEndTime: DispatchTime = DispatchTime.now()
    var gameDurationSec: TimeInterval {
        let nanoTime = self.gameEndTime.uptimeNanoseconds - self.gameStartTime.uptimeNanoseconds
        return Double(nanoTime) / 1_000_000_000
    }
    var gameDurationMin: TimeInterval {
        return self.gameDurationSec / 60
    }
    
    // round number
    var roundNumber: Int = 0
    
    // team stats -- set when the game is over
    var rbStats: TeamStatistics?
    var gyStats: TeamStatistics?
}

extension GameStatistics: CustomStringConvertible {
    public var description: String {
        var win: String = ""
        
        if let winner = self.winner {
            win = "🏆 Team \(winner.emoji) won!"
        } else {
            win = "👔 Tie game!"
        }
        
        return """
        \(win)
        
        Game Duration
          CPU seconds: \(self.gameDurationSec)
          CPU minutes: \(self.gameDurationMin)
        
        """
    }
}

extension GameStatistics {
    public static var csvHeader: String {
        let header = [
            "winner",
            "gameNumRounds",
            "gameDurationSec",
            "gameDurationMin",
            "sumQuantumPower",
            "numQuantumComponentsPurchased",
            "numPiratesHired",
            "numPlanetsVisited",
            "numCopperMined",
            "numHe3Mined",
            "numNiodiumMined",
            "numCopperAcquired",
            "numHe3Acquired",
            "numNiodiumAcquired",
            "numNavigate",
            "numResolve",
            "numDiscover",
            "numMine",
            "numHire",
            "numBuy",
            "numEventCard",
            "numEncounters",
            "encounterBias",
            "numAbortedResolve",
            "numIneffectiveProbe",
            "numTeamProbe",
            "numEventCardDrawn",
            "numMulligan"
        ]
        
        return header.joined(separator: ",")
    }
    
    public var csvDescription: String {
        var winner = "👔"
        if let w = self.winner {
            winner = w.emoji
        }
        
        var fields = [
            winner,
            "\(self.roundNumber)",
            "\(self.gameDurationSec)",
            "\(self.gameDurationMin)",
        ]
        
        var encounterBias = Float(0.0)
        var vals: [String] = []
        
        if let rb = rbStats, let gy = gyStats {
            if rb.numEncounters > 0 {
                encounterBias = Float((rb.numEncountersWon - gy.numEncountersWon) / rb.numEncounters)
            }
            
            var allPlanetsVisited: Set<Planet> = []
            allPlanetsVisited.formUnion(rb.planetsVisited)
            allPlanetsVisited.formUnion(gy.planetsVisited)
            
            vals = [
                "\(rb.quantumPower + gy.quantumPower)",                           // sumQuantumPower
                "\(rb.quantumComponents.count + gy.quantumComponents.count)",     // numQuantumComponentsPurchased
                "\(rb.pirates.count + gy.pirates.count)",                         // numPiratesHired
                "\(allPlanetsVisited.count)",                                     // numPlanetsVisited
                "\(rb.resourcesMined.copper + gy.resourcesMined.copper)",         // numCopperMined
                "\(rb.resourcesMined.he3 + gy.resourcesMined.he3)",               // numHe3Mined
                "\(rb.resourcesMined.niodium + gy.resourcesMined.niodium)",       // numNiodiumMined
                "\(rb.resourcesAcquired.niodium + gy.resourcesAcquired.niodium)", // numCopperAcquired
                "\(rb.resourcesAcquired.he3 + gy.resourcesAcquired.he3)",         // numHe3Acquired
                "\(rb.resourcesAcquired.niodium + gy.resourcesAcquired.niodium)", // numNiodiumAcquired
                "\(rb.numNavigate + gy.numNavigate)",                             // numNavigate
                "\(rb.numResolve + gy.numResolve)",                               // numResolve
                "\(rb.numDiscover + gy.numDiscover)",                             // numDiscover
                "\(rb.numMine + gy.numMine)",                                     // numMine
                "\(rb.numHire + gy.numHire)",                                     // numHire
                "\(rb.numBuy + gy.numBuy)",                                       // numBuy
                "\(rb.numEventCard + gy.numEventCard)",                           // numEventCard
                "\(rb.numEncounters + gy.numEncounters)",                         // numEncounters
                "\(encounterBias)",                                               // encounterBias
                "\(rb.numAbortedResolve + gy.numAbortedResolve)",                 // numAbortedResolve
                "\(rb.numIneffectiveProbe + gy.numIneffectiveProbe)",             // numIneffectiveProbe
                "\(rb.numTeamProbe + gy.numTeamProbe)",                           // numTeamProbe
                "\(rb.numEventCardDrawn + gy.numEventCardDrawn)",                 // numEventCardDrawn
                "\(rb.numMulligan + gy.numMulligan)"                              // numMulligan
            ]
        }
        
        fields.append(contentsOf: vals)
        return fields.joined(separator: ",")
    }
}
