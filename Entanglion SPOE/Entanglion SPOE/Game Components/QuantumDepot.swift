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
    
    func purchasableComponents(givenResources resources: ResourceStack) -> Set<QuantumComponent> {
        var purchasable: Set<QuantumComponent> = []
        
        for component in self.quantumComponents {
            if resources.satisfies(cost: component.resourceCost) {
                purchasable.insert(component)
            }
        }
        
        return purchasable
    }
}

extension QuantumDepot: CustomStringConvertible {
    var description: String {
        return self.quantumComponents.map({ $0.description + "\n" }).reduce("") { (a,b) in a + b }
    }
}
