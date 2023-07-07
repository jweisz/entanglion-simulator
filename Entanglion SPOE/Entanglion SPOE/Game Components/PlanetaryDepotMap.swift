//
//  PlanetaryDepotMap.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

struct PlanetaryDepotMap {
    var depotLocations: [PlanetaryDepot : Planet] = [:]
    var discovered: [Planet : Bool] = [:]
    var logger: EventLogger?
    
    init() {
        // assign depots randomly
        var depots = [
            PlanetaryDepot(.copperMineAlpha),
            PlanetaryDepot(.copperMineBeta),
            PlanetaryDepot(.he3MineAlpha),
            PlanetaryDepot(.he3MineBeta),
            PlanetaryDepot(.niodiumMine),
            PlanetaryDepot(.outpostAlpha),
            PlanetaryDepot(.outpostOmega),
            PlanetaryDepot(.nilDepot)
        ]
        
        // shuffle & place
        depots.shuffle()
        
        for planet in Planet.entanglionPlanets {
            let depot = depots.remove(at: 0)
            self.depotLocations[depot] = planet
        }
        
        // nothing is discovered
        for planet in Planet.entanglionPlanets {
            discovered[planet] = false
        }
        
        // flip a coin to place the quantum depot
        let quantumDepot = PlanetaryDepot(.quantumDepot)
        let centariousDie = CentariousDie()
        if centariousDie.roll() == 0 {
            self.depotLocations[quantumDepot] = .superiousPlus
            self.discovered[.superiousPlus] = true
        } else {
            self.depotLocations[quantumDepot] = .superiousMinus
            self.discovered[.superiousMinus] = true
        }
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🃏 shuffling and placing planetary depots")
    }
}

extension PlanetaryDepotMap {
    var discoveredPlanets: [Planet] {
        return self.discovered.filter() { $0.value == true }.map() { $0.key }
    }
    
    func location(of depot: PlanetaryDepot.DepotType) -> Planet? {
        for d in self.depotLocations.keys {
            if d.depotType == depot {
                return self.depotLocations[d]
            }
        }
        return nil
    }
    
    func isDiscovered(_ planet: Planet) -> Bool {
        if let discovered = self.discovered[planet] {
            return discovered
        } else {
            // anything we aren't tracking is already discovered (like Centarious)
            return true
        }
    }
    
    mutating func discover(_ planet: Planet) -> PlanetaryDepot {
        self.discovered[planet] = true
        guard let depot = self.depot(on: planet) else {
            fatalError("☠️ attempted to discover a planet with no depot present")
        }
        return depot
    }
    
    func depot(on planet: Planet) -> PlanetaryDepot? {
        for (d, p) in self.depotLocations {
            if planet == p {
                return d
            }
        }
        
        return nil
    }
}

extension PlanetaryDepotMap: CustomStringConvertible {
    public var description: String {
        var description = ""
        
        for (d, p) in self.depotLocations {
            if let discovered = self.discovered[p] {
                description = description + "\(p) has \(d) [\(discovered ? "discovered" : "undiscovered")]\n"
            } else {
                description = description + "\(p) has \(d) [⚠️ UNKNOWN DISCOVERY STATE ⚠️]\n"
            }
        }
        
        return description
    }
}
