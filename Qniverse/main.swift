//
//  main.swift
//  Qniverse
//
//  Created by Justin Weisz on 9/26/17.
//  Copyright © 2017 IBM. All rights reserved.
//

import Foundation

import GameplayKit

func simulateAIGames(n: Int, loggingInDirectory dir: URL) {
    // put the results in a directory "simulation_2017-09-29_10.29"
    let now = Date()
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd_HH.mm"
    let time = formatter.string(from: now)
    let runDir = dir.appendingPathComponent("simulation_\(time)", isDirectory: true)
    
    // make the directory
    do {
        try FileManager.default.createDirectory(at: runDir, withIntermediateDirectories: true, attributes: nil)
    } catch let error {
        fatalError("☠️ \(error)")
    }
    
    // make the file
    let statsURL = runDir.appendingPathComponent("stats.csv")
    
    // write the CSV header
    do {
        try "".write(to: statsURL, atomically: true, encoding: .utf8)
        let statsFile = try FileHandle(forWritingTo: statsURL)
        let header = "gameId,\(QniverseStatistics.csvHeader)\n"
        guard let data = header.data(using: .utf8) else {
            fatalError("☠️ unable to write CSV header for stats file")
        }
        statsFile.write(data)
        statsFile.closeFile()
    } catch let error {
        fatalError("☠️ \(error)")
    }
    
    // simulate the games
    let nProc = ProcessInfo.processInfo.activeProcessorCount
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = nProc
    print("🖥 using \(nProc) CPU cores")
    
    for i in 0..<n {
        let gameId = String(format: "%04d", i)
        let logURL = runDir.appendingPathComponent("game_\(gameId).txt")
        
        queue.addOperation({
            print("🤔 simulating game \(gameId)…")
            simulateOneAIGame(withGameId: gameId, appendingStatsTo: statsURL, storingGameLogTo: logURL)
            print("😇 simulation of game \(gameId) is complete")
        })
    }
    
    while queue.operationCount > 0 {
        Thread.sleep(forTimeInterval: 10)
    }
    
    print("🤖 the robot uprising has completed")
}

func simulateOneAIGame(withGameId gameId: String, appendingStatsTo statsURL: URL, storingGameLogTo logURL: URL) {
    do {
        let statsFile = try FileHandle(forUpdating: statsURL)
        
        // create the file logger
        guard let fileLogger = FileEventLogger(to: logURL) else {
            fatalError("☠️ could not open stats file at URL: \(logURL)")
        }
        
        // run the game
        let stats = runGameWithAIStrategist(loggingWith: fileLogger)
        
        // write the stats
        guard let statsLine = "\(gameId),\(stats.csvDescription)\n".data(using: .utf8) else {
            fatalError("☠️ could not encode stats as unicode")
        }
        statsFile.seekToEndOfFile()
        statsFile.write(statsLine)
        statsFile.closeFile()
    } catch let error {
        fatalError("☠️ \(error)")
    }
}

@discardableResult
func runGameWithAIStrategist(loggingWith logger: EventLogger? = nil, stoppingAtTurnCount maximumTurnCount: Int = 200) -> QniverseStatistics {
    let game = Qniverse(loggingWith: logger)
    let randomSource = GKARC4RandomSource()
    
    let strategist = GKMinmaxStrategist()
    //let strategist = GKMonteCarloStrategist()
    strategist.gameModel = game
    strategist.randomSource = randomSource
    
    // each full turn has a depth of 6: START (other) NAV 1 (other) NAV 2 (other) RETRIEVE
    strategist.maxLookAheadDepth = 0 // this will be set for real below
    
    var gameOver = false
    
    // emit the log after init() has happened
    game.gameLog?.log("\(game)")
    game.gameLog?.emitLog()
    
    while !gameOver && game.stats.turnCounter < maximumTurnCount {
        game.gameLog?.log("🤔 strategist searching for the best move…")
        game.gameLog?.emitLog()
        
        // if there is only one valid move, make it. this seems to save a lot of time
        // with the AI.
        guard let activePlayer = game.activePlayer else { fatalError("☠️ game has no active player") }
        let validMoves = game.gameModelUpdates(for: activePlayer)
        if validMoves?.count == 1, let move = validMoves?.first {
            game.gameLog?.log("😏 strategist only has one move: \(move)")
            
            // apply the move
            game.apply(move)
            
            // print out the state of the game after the move
            game.gameLog?.log("\(game)")
            game.gameLog?.emitLog()
            continue
        }
        
        // reduce look-ahead depth when a mechanic card is in play as it tends to
        // explode the state space a bit
        if game.activeSpaceship.eventCards.containsCard(ofType: .theMechanic) ||
            game.otherSpaceship.eventCards.containsCard(ofType: .theMechanic) {
            strategist.maxLookAheadDepth = 6
        } else {
            // this looks ahead 2 full turns plus a little extra, in hopes that
            // the spaceships don't start passing their turns back and forth
            // when they get stuck in centarious with one or two components left
            // to retrieve
            strategist.maxLookAheadDepth = 8
        }
        
        // try to find the top 3 moves
        /*var moves: [Turn: Int] = [:]
        var actions: [String: Int] = [:]
        for _ in 0..<3 {
            guard let move = strategist.bestMoveForActivePlayer() else { break }
            guard let turn = move as? Turn else { break }
            if let count = actions[turn.action.description] {
                actions[turn.action.description] = count + 1
                moves[turn] = count + 1
            } else {
                actions[turn.action.description] = 1
                moves[turn] = 1
            }
            game.gameLog?.log("🤔 strategist considering move: \(move) [value: \(move.value)]")
        }
        
        var best: GKGameModelUpdate? = nil
        
        if actions.keys.count < 3 {
            // pick the one with the most votes
            let sorted = Array(moves.keys).sorted(by: {moves[$0] ?? 0 > moves[$1] ?? 0})
            best = sorted.first
            if let best = best {
                game.gameLog?.log("😏 consensus says: \(best) [value: \(best.value)]")
            }
        } else {
            // three different moves chosen, pick the one with the highest value
            let sorted = moves.keys.sorted(by: {$0.value > $1.value})
            best = sorted.first
            if let best = best {
                game.gameLog?.log("😏 no consensus, highest value says: \(best) [value: \(best.value)]")
            }
        }*/
        
//        if let move = strategist.randomMove(for: activePlayer, fromNumberOfBestMoves: 5) {
        if let move = strategist.bestMoveForActivePlayer() {
            game.gameLog?.log("😏 strategist selected a move: \(move) [value: \(move.value)]")
            
            // apply the move
            game.apply(move)
            
            // print out the state of the game after the move
            game.gameLog?.log("\(game)")
            game.gameLog?.emitLog()
        } else {
            gameOver = true
            game.gameLog?.log("😲 strategist didn't find a best move, so its game over")
            game.gameLog?.log("\(game)")
        }
        
//        guard let activePlayer = game.activePlayer else { fatalError("☠️ game has no active player") }
        gameOver = game.isWin(for: activePlayer) || game.isLoss(for: activePlayer)
    }
    
    if game.stats.turnCounter >= maximumTurnCount {
        game.gameLog?.log("~~~ GAME OVER [ended at turn \(maximumTurnCount)] ~~~")
    } else {
        game.gameLog?.log("~~~ GAME OVER [finished] ~~~")
    }
    game.gameLog?.log("\(game.stats)")
    game.gameLog?.emitLog()
    
    return game.stats
}

func runGameWithRandomMoves(loggingWith logger: EventLogger? = nil) -> QniverseStatistics {
    let game = Qniverse(loggingWith: logger)
    
    var gameOver = false
    while !gameOver {
        game.gameLog?.log("\(game)")
        game.gameLog?.emitLog()
        
        guard let activePlayer = game.activePlayer else { fatalError("☠️ there is no active player") }
        
        if let updates = game.gameModelUpdates(for: activePlayer) {
            let randIdx = Int(arc4random_uniform(UInt32(updates.count)))
            let move = updates[randIdx]
            game.gameLog?.log("🤔 making move: \(move)  [possible moves: \(updates)]")
            game.apply(move)
            game.gameLog?.emitLog()
        } else {
            fatalError("☠️ player can't make any moves")
        }
        
        gameOver = game.isWin(for: activePlayer) || game.isLoss(for: activePlayer)
    }
    
    game.gameLog?.log("\(game)")
    game.gameLog?.emitLog()
    
    game.gameLog?.log("~~~ GAME OVER ~~~")
    game.gameLog?.log("\(game.stats)")
    game.gameLog?.emitLog()
    
    return game.stats
}

func testEventCardStack() {
    var eventCardStack = EventCardStack()
    for _ in 0...10 {
        eventCardStack.shuffle()
        
        var drawn: [EventCard] = []
        for _ in 0..<8 {
            let card = eventCardStack.draw()
            drawn.append(card)
            eventCardStack.discard(card: card)
        }
        print("\(drawn)")
    }
}

func testDetectionRate() {
    var detectionRate = DetectionRate()
    
    for _ in 0..<DetectionRate.values.count + 1 {
        print("\(detectionRate)")
        detectionRate = detectionRate.next
    }
    
    for _ in 0..<DetectionRate.values.count + 1 {
        print("\(detectionRate)")
        detectionRate = detectionRate.previous
    }
}

//let start = DispatchTime.now()
//runGameWithAIStrategist()
//let end = DispatchTime.now()
//let nanoTime = end.uptimeNanoseconds - start.uptimeNanoseconds
//let timeInterval = Double(nanoTime) / 1_000_000_000
//print("simulation time: \(timeInterval) seconds")

//testEventCardStack()
//testDetectionRate()

var n: Int = 3

for i in 0..<CommandLine.arguments.count {
    if CommandLine.arguments[i] == "-n" {
        if i+1 < CommandLine.arguments.count {
            if let num = Int(CommandLine.arguments[i+1]) {
                n = num
            }
        }
    }
}

print("🤖 running \(n) AI simulations…")

guard let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else {
    fatalError("☠️ could not get reference to ~/Desktop from the FileManager")
}
let simulationDir = desktop.appendingPathComponent("qniverse_ai", isDirectory: true)
simulateAIGames(n: n, loggingInDirectory: simulationDir)
