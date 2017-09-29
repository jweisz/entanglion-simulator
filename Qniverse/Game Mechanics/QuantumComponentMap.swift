//
//  QuantumComponentMap.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

struct QuantumComponentMap {
    var componentLocations: [QuantumComponent : Planet] = [:]
    var logger: EventLogger?
    
    init() {
        // assign components randomly
        var components = [
            QuantumComponent(.controlInfrastructure),
            QuantumComponent(.coolingSystem),
            QuantumComponent(.magneticShielding),
            QuantumComponent(.physicalQubits),
            QuantumComponent(.quantumErrorCorrection),
            QuantumComponent(.quantumGates),
            QuantumComponent(.quantumProgramming),
            QuantumComponent(.qubitInterconnect)
        ]
        
        // shuffle & place
        components.shuffle()
        
        for planet in Planet.planetsWithComponents {
            let component = components.remove(at: 0)
            self.componentLocations[component] = planet
        }
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
        self.logger?.log("🃏 shuffling and placing quantum components")
    }
    
    func location(of component: QuantumComponent) -> Planet? {
        return self.componentLocations[component]
    }
    
    func components(on planet: Planet) -> [QuantumComponent] {
        var components: [QuantumComponent] = []
        
        for (c, p) in self.componentLocations {
            if planet == p {
                components.append(c)
            }
        }
        
        return components
    }
    
    mutating func removeComponent(from planet: Planet) -> QuantumComponent? {
        var component: QuantumComponent? = nil
        
        // figure out what component is on this planet
        for (c, p) in self.componentLocations {
            if p == planet {
                component = c
            }
        }
        
        if let c = component {
            self.componentLocations[c] = nil
            return c
        }
        
        return nil
    }
    
    var remainingComponents: [QuantumComponent] {
        return Array(self.componentLocations.keys)
    }
}

extension QuantumComponentMap: CustomStringConvertible {
    public var description: String {
        var description = ""
        
        for planet in Planet.planetsWithComponents {
            let components = self.components(on: planet)
            if components.count > 0 {
                let componentList = components.map { "\($0)" }.joined(separator: ", ")
                description = description + "\(planet) has \(componentList)\n"
            }
        }
        
        return description
    }
}
