//
//  main.swift
//  Entanglion SPOE
//
//  Created by Justin Weisz on 7/5/23.
//  Copyright © 2023 IBM. All rights reserved.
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
        let header = "gameId,\(GameStatistics.csvHeader)\n"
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
func runGameWithAIStrategist(loggingWith logger: EventLogger? = nil, stoppingAtTurnCount maximumTurnCount: Int = 500) -> GameStatistics {
    let game = EntanglionSPOE(loggingWith: logger)
    let randomSource = GKARC4RandomSource()
    
//    let strategist = GKMonteCarloStrategist()
//    strategist.budget = 5
//    strategist.explorationParameter = 6
//    strategist.gameModel = game
//    strategist.randomSource = randomSource
    
    let strategist = GKMinmaxStrategist()
    strategist.gameModel = game
    strategist.randomSource = randomSource
    strategist.maxLookAheadDepth = 9
    
    var gameOver = false
    
    // emit the log after init() has happened
    game.gameLog?.log("\n\(game)\n")
    game.gameLog?.emitLog()
    
    repeat {
        game.gameLog?.log("🤔 strategist searching for the best move for \(game.activeTeam.emoji)…")
        game.gameLog?.emitLog()
        
        guard let activePlayer = game.activePlayer else { fatalError("☠️ game has no active player") }
        let validMoves = game.gameModelUpdates(for: activePlayer)
        
        // if there is only one valid move, make it. this seems to save a lot of time
        // with the AI.
        var move: GKGameModelUpdate?
        
        if validMoves?.count == 1 {
            move = validMoves?.first ?? nil
            game.gameLog?.log("😁 strategist only has one move available")
            
//            // apply the move
//            game.apply(move)
//
//            // print out the state of the game after the move
//            game.gameLog?.log("\n\(game)\n")
//            game.gameLog?.emitLog()
//
//            gameOver = game.isWin(for: activePlayer) || game.isLoss(for: activePlayer) || game.isFinished()
//            continue
        } else {
            // muck with the search depth based on the phase of the turn
            switch game.turnPhase {
            case .start:
                strategist.maxLookAheadDepth = 1
            case .navigate:
                // only look ahead until the end of Navigate, assuming
                // all engine card slots will be filled
                let freeSlots = GameConstants.ENGINE_CARD_TRACK_SLOTS - game.activeEngineTrack.track.count
                strategist.maxLookAheadDepth = max(freeSlots, 1)
//                game.gameLog?.log("🌈 in Navigate phase, search depth is \(strategist.maxLookAheadDepth)")
            case .resolve:
                // there's only one choice, really, which is to flip the
                // next card or play an event…
                strategist.maxLookAheadDepth = 1
            case .preAction:
                strategist.maxLookAheadDepth = 1
            case .action:
                strategist.maxLookAheadDepth = 1
            case .cleanup:
                strategist.maxLookAheadDepth = 1
            }
            
            game.gameLog?.log("🤔 more than one move available, searching for the best move [search depth = \(strategist.maxLookAheadDepth)]…")
            move = strategist.bestMoveForActivePlayer()
        }
        
        guard let m = move else {
            fatalError("😱 strategist didn't find a best move, so its game over")
        }
        
        game.gameLog?.log("😏 strategist selected a move: \(m) [value: \(m.value)]")
            
        // apply the move
        game.apply(m)
            
        // print out the state of the game after the move
        game.gameLog?.log("\n\(game)\n")
        game.gameLog?.emitLog()
        
        gameOver = game.isWin(for: activePlayer) || game.isLoss(for: activePlayer) || game.isFinished()
    } while !gameOver
    
    // who won?
    if game.isWin(for: game.redBlueTeam) {
        game.stats.winner = game.redBlueTeam
    } else if game.isWin(for: game.greenYellowTeam) {
        game.stats.winner = game.greenYellowTeam
    }
    
    game.gameLog?.log("~~~ Game Statistics ~~~")
    game.gameLog?.log("\(game.stats)")
    game.gameLog?.log("\(game.redBlueTeam.stats)")
    game.gameLog?.log("\(game.greenYellowTeam.stats)")
    game.gameLog?.emitLog()
    
    return game.stats
}

func runGameWithRandomMoves(loggingWith logger: EventLogger? = nil) -> GameStatistics {
    let game = EntanglionSPOE(loggingWith: logger)
    
    var gameOver = false
    repeat {
        game.gameLog?.log("\n\(game)\n")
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
        
        gameOver = game.isWin(for: activePlayer) || game.isLoss(for: activePlayer) || game.isFinished()
    } while !gameOver
    
    game.gameLog?.log("\n\(game)\n")
    game.gameLog?.emitLog()
    
    game.gameLog?.log("~~~ GAME OVER ~~~")
    game.gameLog?.log("\(game.stats)")
    game.gameLog?.emitLog()
    
    return game.stats
}


// MARK: - Main code

var n: Int = 1

for i in 0..<CommandLine.arguments.count {
    if CommandLine.arguments[i] == "-n" {
        if i+1 < CommandLine.arguments.count {
            if let num = Int(CommandLine.arguments[i+1]) {
                n = num
            }
        }
    }
}

if n == 1 {
    print("🤖 running one AI simulation on the console…")
    let logger = ConsoleEventLogger()
    
    let start = DispatchTime.now()
    let _ = runGameWithAIStrategist(loggingWith: logger)
//    let _ = runGameWithRandomMoves(loggingWith: logger)
    let end = DispatchTime.now()
    
    let nanoTime = end.uptimeNanoseconds - start.uptimeNanoseconds
    let timeInterval = Double(nanoTime) / 1_000_000_000
    print("simulation time: \(timeInterval) seconds")
    
} else {
    print("🤖 running \(n) AI simulations…")
    
    guard let desktop = FileManager.default.urls(for: .desktopDirectory, in: .userDomainMask).first else {
        fatalError("☠️ could not get reference to ~/Desktop from the FileManager")
    }
    let simulationDir = desktop.appendingPathComponent(GameConstants.SIMULATION_DIR, isDirectory: true)
    simulateAIGames(n: n, loggingInDirectory: simulationDir)
}
