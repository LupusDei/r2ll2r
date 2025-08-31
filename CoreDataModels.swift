//
//  CoreDataModels.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import Foundation
import CoreData

// MARK: - Core Data Entities

@objc(ChildProgress)
public class ChildProgress: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var totalStars: Int32
    @NSManaged public var wordsLearned: [String]
    @NSManaged public var levelsCompleted: [String]
    @NSManaged public var lastPlayedDate: Date
    @NSManaged public var currentStreak: Int32
    @NSManaged public var favoriteActivity: String?

    // Computed properties for easier access
    var wordsLearnedArray: [String] {
        get { wordsLearned }
        set { wordsLearned = newValue }
    }

    var levelsCompletedArray: [String] {
        get { levelsCompleted }
        set { levelsCompleted = newValue }
    }
}

@objc(WordProgress)
public class WordProgress: NSManagedObject {
    @NSManaged public var word: String
    @NSManaged public var correctAttempts: Int32
    @NSManaged public var totalAttempts: Int32
    @NSManaged public var lastPracticed: Date
    @NSManaged public var masteryLevel: Double // 0.0 to 1.0

    var accuracy: Double {
        return totalAttempts > 0 ? Double(correctAttempts) / Double(totalAttempts) : 0.0
    }
}

@objc(GameSession)
public class GameSession: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var activityType: String // "story_builder", "phoneme_matching", "sight_words", "comprehension"
    @NSManaged public var startTime: Date
    @NSManaged public var endTime: Date?
    @NSManaged public var starsEarned: Int32
    @NSManaged public var wordsPracticed: [String]
    @NSManaged public var successRate: Double

    var duration: TimeInterval? {
        guard let endTime = endTime else { return nil }
        return endTime.timeIntervalSince(startTime)
    }
}

// MARK: - Data Manager

class DataManager {
    static let shared = DataManager()

    private init() {}

    // MARK: - Child Progress Management

    func getChildProgress() -> ChildProgress {
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

        let fetchRequest: NSFetchRequest<ChildProgress> = ChildProgress.fetchRequest()
        fetchRequest.fetchLimit = 1

        do {
            let results = try context.fetch(fetchRequest)
            if let existingProgress = results.first {
                return existingProgress
            } else {
                // Create new progress record
                let newProgress = ChildProgress(context: context)
                newProgress.id = UUID()
                newProgress.totalStars = 0
                newProgress.wordsLearned = []
                newProgress.levelsCompleted = []
                newProgress.lastPlayedDate = Date()
                newProgress.currentStreak = 1
                newProgress.favoriteActivity = nil

                try context.save()
                return newProgress
            }
        } catch {
            print("Error fetching child progress: \(error)")
            // Return a temporary object if fetch fails
            let tempProgress = ChildProgress(context: context)
            tempProgress.id = UUID()
            tempProgress.totalStars = 0
            tempProgress.wordsLearned = []
            tempProgress.levelsCompleted = []
            tempProgress.lastPlayedDate = Date()
            tempProgress.currentStreak = 1
            return tempProgress
        }
    }

    func updateStars(_ stars: Int32) {
        let progress = getChildProgress()
        progress.totalStars += stars
        progress.lastPlayedDate = Date()
        saveContext()
    }

    func addLearnedWord(_ word: String) {
        let progress = getChildProgress()
        if !progress.wordsLearned.contains(word) {
            progress.wordsLearned.append(word)
            saveContext()
        }
    }

    func markLevelCompleted(_ levelId: String) {
        let progress = getChildProgress()
        if !progress.levelsCompleted.contains(levelId) {
            progress.levelsCompleted.append(levelId)
            saveContext()
        }
    }

    // MARK: - Word Progress Management

    func getWordProgress(for word: String) -> WordProgress {
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

        let fetchRequest: NSFetchRequest<WordProgress> = WordProgress.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "word == %@", word)
        fetchRequest.fetchLimit = 1

        do {
            let results = try context.fetch(fetchRequest)
            if let existingProgress = results.first {
                return existingProgress
            } else {
                // Create new word progress record
                let newProgress = WordProgress(context: context)
                newProgress.word = word
                newProgress.correctAttempts = 0
                newProgress.totalAttempts = 0
                newProgress.lastPracticed = Date()
                newProgress.masteryLevel = 0.0

                try context.save()
                return newProgress
            }
        } catch {
            print("Error fetching word progress: \(error)")
            // Return temporary object
            let tempProgress = WordProgress(context: context)
            tempProgress.word = word
            tempProgress.correctAttempts = 0
            tempProgress.totalAttempts = 0
            tempProgress.lastPracticed = Date()
            tempProgress.masteryLevel = 0.0
            return tempProgress
        }
    }

    func recordWordAttempt(word: String, correct: Bool) {
        let wordProgress = getWordProgress(for: word)
        wordProgress.totalAttempts += 1
        if correct {
            wordProgress.correctAttempts += 1
        }
        wordProgress.lastPracticed = Date()
        wordProgress.masteryLevel = wordProgress.accuracy

        saveContext()
    }

    // MARK: - Game Session Management

    func startGameSession(activityType: String) -> GameSession {
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

        let session = GameSession(context: context)
        session.id = UUID()
        session.activityType = activityType
        session.startTime = Date()
        session.starsEarned = 0
        session.wordsPracticed = []
        session.successRate = 0.0

        do {
            try context.save()
        } catch {
            print("Error saving game session: \(error)")
        }

        return session
    }

    func endGameSession(_ session: GameSession, starsEarned: Int32, wordsPracticed: [String], successRate: Double) {
        session.endTime = Date()
        session.starsEarned = starsEarned
        session.wordsPracticed = wordsPracticed
        session.successRate = successRate

        saveContext()
    }

    // MARK: - Helper Methods

    private func saveContext() {
        (UIApplication.shared.delegate as! AppDelegate).saveContext()
    }

    func resetAllProgress() {
        let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

        let progressFetch: NSFetchRequest<NSFetchRequestResult> = ChildProgress.fetchRequest()
        let wordFetch: NSFetchRequest<NSFetchRequestResult> = WordProgress.fetchRequest()
        let sessionFetch: NSFetchRequest<NSFetchRequestResult> = GameSession.fetchRequest()

        let deleteProgress = NSBatchDeleteRequest(fetchRequest: progressFetch)
        let deleteWords = NSBatchDeleteRequest(fetchRequest: wordFetch)
        let deleteSessions = NSBatchDeleteRequest(fetchRequest: sessionFetch)

        do {
            try context.execute(deleteProgress)
            try context.execute(deleteWords)
            try context.execute(deleteSessions)
            try context.save()
        } catch {
            print("Error resetting progress: \(error)")
        }
    }
}

// MARK: - Core Data Model Extension

extension NSManagedObject {
    convenience init(context: NSManagedObjectContext) {
        let entityName = String(describing: type(of: self))
        let entity = NSEntityDescription.entity(forEntityName: entityName, in: context)!
        self.init(entity: entity, insertInto: context)
    }
}
