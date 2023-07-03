//
//  CollectionExtensions.swift
//  Entanglion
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
//            let d: Int = numericCast(arc4random_uniform(numericCast(unshuffledCount)))
            let d: Int = Int(arc4random_uniform(numericCast(unshuffledCount)))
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
    /// Returns a random element from the set.
    func randomElement() -> Element {
        let array = Array(self)
        let randomIndex = Int(arc4random_uniform(UInt32(array.count)))
        return array[randomIndex]
    }
}

extension Array {
    /// Returns a random element from the array.
    func randomElement() -> Element {
        let randomIndex = Int(arc4random_uniform(UInt32(self.count)))
        return self[randomIndex]
    }
    
    /// Returns an array with all possible permutations of the elements.
    func permutations() -> [[Element]] {
        func permuteWirth(_ array: [Element], _ n: Int) -> [[Element]] {
            var permutations: [[Element]] = []
            if n == 0 {
                permutations.append(array)
            } else {
                var copy = array
                permutations.append(contentsOf: permuteWirth(copy, n - 1))
                for i in 0..<n {
                    copy.swapAt(i, n)
                    permutations.append(contentsOf: permuteWirth(copy, n - 1))
                    copy.swapAt(i, n)
                }
            }
            
            return permutations
        }
        
        return permuteWirth(self, self.count - 1)
    }
}

