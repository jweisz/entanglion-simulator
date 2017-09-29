//
//  CollectionExtensions.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

extension MutableCollection {
    /// Shuffles the contents of this collection.
    mutating func shuffle() {
        let c = self.count
        guard c > 1 else { return }
        
        for (firstUnshuffled, unshuffledCount) in zip(indices, stride(from: c, to: 1, by: -1)) {
            let d: IndexDistance = numericCast(arc4random_uniform(numericCast(unshuffledCount)))
            let i = index(firstUnshuffled, offsetBy: d)
            swapAt(firstUnshuffled, i)
        }
    }
}

extension Sequence {
    /// Returns an array with the contents of this sequence, shuffled.
    func shuffled() -> [Element] {
        var result = Array(self)
        result.shuffle()
        return result
    }
}

extension Set {
    /// Returns a random element from the set
    func randomElement() -> Element {
        guard let first = Array(self).shuffled().first else {
            fatalError("☠️ cannot get random element from a set")
        }
        return first
    }
}
