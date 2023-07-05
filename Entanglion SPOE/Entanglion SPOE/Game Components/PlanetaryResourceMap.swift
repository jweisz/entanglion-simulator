//
//  PlanetaryResourceMap.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
//

import Foundation

struct PlanetaryResourceMap {
    var resourceMap: [Planet : ResourceStack] = [:]
    var logger: EventLogger?
    
    init() {
        // no resources anywhere
        for planet in Planet.entanglionPlanets {
            self.resourceMap[planet] = ResourceStack()
        }
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🪨 initializing planetary resources")
    }
    
    func resources(on planet: Planet) -> ResourceStack {
        if let r = self.resourceMap[planet] {
            return r
        } else {
            return ResourceStack()
        }
    }
    
    mutating func updateResources(on planet: Planet, to newResources: ResourceStack) {
        self.resourceMap[planet] = newResources
    }
}

extension PlanetaryResourceMap: CustomStringConvertible {
    public var description: String {
        var description = ""
        
        for (p, r) in self.resourceMap {
            description = description + "\(p) has these resources: \(r)\n"
        }
        
        return description
    }
}
