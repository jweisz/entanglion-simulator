//
//  PlanetaryDepotMap.swift
//  Entanglion
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

struct PlanetaryDepotMap {
    var depotLocations: [PlanetaryDepot : Planet] = [:]
    var logger: EventLogger?
    
    init() {
        // assign depots randomly
        var depots = [
            PlanetaryDepot(.copperMineAlpha),
            PlanetaryDepot(.copperMineBeta),
            PlanetaryDepot(.he3MineAlpha),
            PlanetaryDepot(.he3MineBeta),
            PlanetaryDepot(.niobiumMine),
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
        
        // flip a coin to place the quantum depot
        let quantumDepot = PlanetaryDepot(.quantumDepot)
        let centariousDie = CentariousDie()
        if centariousDie.roll() == 0 {
            self.depotLocations[quantumDepot] = .superiousPlus
        } else {
            self.depotLocations[quantumDepot] = .superiousMinus
        }
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🃏 shuffling and placing planetary depots")
    }
    
    func location(of depot: PlanetaryDepot) -> Planet? {
        return self.depotLocations[depot]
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
            description = description + "\(p) has \(d)\n"
        }
        
        return description
    }
}
