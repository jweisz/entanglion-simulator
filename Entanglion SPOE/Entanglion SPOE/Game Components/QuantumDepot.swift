//
//  QuantumDepot.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//

import Foundation

struct QuantumDepot {
    let uuid = UUID()
    
    var quantumComponents: Set<QuantumComponent> = []
    
    var logger: EventLogger?
    
    init() {
        for c in QuantumComponent.ComponentType.allCases {
            self.quantumComponents.insert(QuantumComponent(c))
        }
    }
    
    init(withLogger logger: EventLogger?) {
        self.init()
        self.logger = logger
    }
}

extension QuantumDepot {
    mutating func purchase(_ component: QuantumComponent) {
        self.quantumComponents.remove(component)
    }
    
    mutating func refund(_ component: QuantumComponent) {
        self.quantumComponents.insert(component)
    }
    
    func purchasableComponents(given resources: ResourceStack) -> Set<QuantumComponent> {
        var purchasable: Set<QuantumComponent> = []
        
        for component in self.quantumComponents {
            if resources.satisfies(cost: component.resourceCost) {
                purchasable.insert(component)
            }
        }
        
        return purchasable
    }
    
    func resourcePriorities(given resources: ResourceStack) -> [ResourceStack.ResourceType] {
        // figure out how close we are to each item in the depot
        var componentResourcesNeeded: [QuantumComponent : ResourceStack] = [:]
        
        for c in self.quantumComponents {
            componentResourcesNeeded[c] = resources - c.resourceCost
        }
        
        let sortedComponentResourcesNeeded = componentResourcesNeeded.sorted { $0.value.count < $1.value.count }
        
        if let cheapestComponent = sortedComponentResourcesNeeded.first {
            // the swift gorp is strong :)
            // essentially, figure out which quantum component we are closest to buying
            // and which resources we would need to buy it to determine which priorities we should
            // take the resources in
            let cheapestResources = cheapestComponent.value
            let resourcesNeeded = resources - cheapestResources
            var resourcePriorities: [ResourceStack.ResourceType : Int] = [:]
            resourcePriorities[.copper] = resourcesNeeded.copper
            resourcePriorities[.he3] = resourcesNeeded.he3
            resourcePriorities[.niodium] = resourcesNeeded.niodium
            
            let sortedResourcePriorities = resourcePriorities.sorted { $0.value < $1.value }.map { $0.0 }
            
            return sortedResourcePriorities
        } else {
            // maybe everything was purchased?
            return [.niodium, .he3, .copper]
        }
    }
}

extension QuantumDepot: CustomStringConvertible {
    var description: String {
        return self.quantumComponents.description + "\n"
    }
}
