//
//  PhonemeMatchingViewController.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import UIKit
import AVFoundation
import SpriteKit

class PhonemeMatchingViewController: UIViewController {

    // MARK: - Properties
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var audioPlayer: AVAudioPlayer?

    // Game state
    private var currentGameType: GameType = .soundMatching
    private var currentRound = 0
    private var correctAnswers = 0
    private var currentPhoneme: PhonemeData?
    private var gameSession: GameSession?

    // UI Elements
    private var gameSceneView: SKView!
    private var instructionLabel: UILabel!
    private var soundButton: UIButton!
    private var optionButtons: [UIButton] = []
    private var progressView: UIProgressView!
    private var scoreLabel: UILabel!
    private var backButton: UIButton!

    // Game data
    private let phonemes = PhonemeData.samplePhonemes
    private let roundsPerGame = 5

    // MARK: - Enums
    enum GameType {
        case soundMatching
        case letterBlending
        case wordBuilding
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAccessibility()
        startNewGame()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        speechSynthesizer.stopSpeaking(at: .immediate)
        audioPlayer?.stop()
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(named: "PastelBlue")

        // Game scene view (using SpriteKit)
        setupGameScene()

        // Instruction label
        setupInstructionLabel()

        // Sound button
        setupSoundButton()

        // Option buttons
        setupOptionButtons()

        // Progress and score
        setupProgressAndScore()

        // Back button
        setupBackButton()
    }

    private func setupGameScene() {
        gameSceneView = SKView(frame: CGRect(x: 20, y: 100, width: view.bounds.width - 40, height: 200))
        gameSceneView.backgroundColor = .clear
        gameSceneView.layer.borderWidth = 2
        gameSceneView.layer.borderColor = UIColor(named: "PastelGreen")?.cgColor
        gameSceneView.layer.cornerRadius = 15

        // Create and present the game scene
        let scene = PhonemeGameScene(size: gameSceneView.bounds.size)
        scene.scaleMode = .aspectFill
        scene.backgroundColor = .clear
        gameSceneView.presentScene(scene)

        view.addSubview(gameSceneView)
    }

    private func setupInstructionLabel() {
        instructionLabel = UILabel(frame: CGRect(x: 20, y: gameSceneView.frame.maxY + 20, width: view.bounds.width - 40, height: 50))
        instructionLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        instructionLabel.textColor = UIColor(named: "PastelGreen")
        instructionLabel.textAlignment = .center
        instructionLabel.numberOfLines = 2
        instructionLabel.adjustsFontSizeToFitWidth = true
        instructionLabel.minimumScaleFactor = 0.8
        view.addSubview(instructionLabel)
    }

    private func setupSoundButton() {
        soundButton = UIButton(frame: CGRect(x: view.center.x - 50, y: instructionLabel.frame.maxY + 20, width: 100, height: 60))
        soundButton.setTitle("🔊 Listen", for: .normal)
        soundButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        soundButton.backgroundColor = UIColor(named: "PastelYellow")
        soundButton.layer.cornerRadius = 15
        soundButton.layer.shadowColor = UIColor.black.cgColor
        soundButton.layer.shadowOpacity = 0.2
        soundButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        soundButton.layer.shadowRadius = 8
        soundButton.addTarget(self, action: #selector(playSound), for: .touchUpInside)
        view.addSubview(soundButton)
    }

    private func setupOptionButtons() {
        let buttonWidth: CGFloat = 120
        let buttonHeight: CGFloat = 80
        let spacing: CGFloat = 15
        let startY: CGFloat = soundButton.frame.maxY + 30

        for i in 0..<4 {
            let row = i / 2
            let col = i % 2
            let x = 20 + CGFloat(col) * (buttonWidth + spacing)
            let y = startY + CGFloat(row) * (buttonHeight + spacing)

            let button = UIButton(frame: CGRect(x: x, y: y, width: buttonWidth, height: buttonHeight))
            button.backgroundColor = UIColor(named: "PastelGreen")
            button.layer.cornerRadius = 12
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOpacity = 0.2
            button.layer.shadowOffset = CGSize(width: 0, height: 4)
            button.layer.shadowRadius = 8
            button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
            button.titleLabel?.numberOfLines = 2
            button.titleLabel?.textAlignment = .center
            button.addTarget(self, action: #selector(optionSelected(_:)), for: .touchUpInside)
            button.tag = i
            button.isHidden = true

            optionButtons.append(button)
            view.addSubview(button)
        }
    }

    private func setupProgressAndScore() {
        progressView = UIProgressView(frame: CGRect(x: 20, y: view.bounds.height - 120, width: view.bounds.width - 40, height: 4))
        progressView.progressTintColor = UIColor(named: "PastelGreen")
        progressView.trackTintColor = UIColor.systemGray4
        progressView.progress = 0.0
        view.addSubview(progressView)

        scoreLabel = UILabel(frame: CGRect(x: 20, y: progressView.frame.maxY + 10, width: view.bounds.width - 40, height: 30))
        scoreLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        scoreLabel.textColor = UIColor(named: "PastelBlue")
        scoreLabel.textAlignment = .center
        view.addSubview(scoreLabel)
    }

    private func setupBackButton() {
        backButton = UIButton(frame: CGRect(x: 20, y: view.bounds.height - 70, width: 80, height: 40))
        backButton.setTitle("⬅️ Back", for: .normal)
        backButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        backButton.backgroundColor = UIColor.systemGray4
        backButton.layer.cornerRadius = 8
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        view.addSubview(backButton)
    }

    // MARK: - Game Logic
    private func startNewGame() {
        currentRound = 0
        correctAnswers = 0
        gameSession = DataManager.shared.startGameSession(activityType: "phoneme_matching")
        updateUI()
        nextRound()
    }

    private func nextRound() {
        guard currentRound < roundsPerGame else {
            endGame()
            return
        }

        currentRound += 1
        currentPhoneme = phonemes.randomElement()

        // Update progress
        let progress = Float(currentRound - 1) / Float(roundsPerGame)
        progressView.setProgress(progress, animated: true)

        updateUI()
        showRound()
    }

    private func showRound() {
        guard let phoneme = currentPhoneme else { return }

        // Update instruction
        switch currentGameType {
        case .soundMatching:
            instructionLabel.text = "Listen to the sound and tap the matching letter!"
        case .letterBlending:
            instructionLabel.text = "Listen to the sounds and find the word they make!"
        case .wordBuilding:
            instructionLabel.text = "Build the word by tapping the correct letters!"
        }

        // Show options
        let options = generateOptions(for: phoneme)
        for (index, button) in optionButtons.enumerated() {
            if index < options.count {
                button.setTitle(options[index], for: .normal)
                button.isHidden = false
                button.isEnabled = true
                button.alpha = 1.0
                button.backgroundColor = UIColor(named: "PastelGreen")
            } else {
                button.isHidden = true
            }
        }

        // Update SpriteKit scene
        if let scene = gameSceneView.scene as? PhonemeGameScene {
            scene.showPhoneme(phoneme)
        }

        // Auto-play sound after short delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.playCurrentSound()
        }
    }

    private func generateOptions(for phoneme: PhonemeData) -> [String] {
        var options = [phoneme.letter]

        // Add 3 incorrect options
        let allLetters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
        var availableLetters = allLetters.filter { $0 != phoneme.letter.first }

        for _ in 0..<3 {
            if let randomLetter = availableLetters.randomElement() {
                options.append(String(randomLetter))
                availableLetters.removeAll { $0 == randomLetter }
            }
        }

        return options.shuffled()
    }

    @objc private func playSound() {
        playCurrentSound()
    }

    private func playCurrentSound() {
        guard let phoneme = currentPhoneme else { return }

        // Use speech synthesis for phoneme sounds
        speak(text: phoneme.soundDescription, rate: 0.3)

        // Visual feedback
        soundButton.backgroundColor = UIColor.systemYellow
        UIView.animate(withDuration: 0.5) {
            self.soundButton.backgroundColor = UIColor(named: "PastelYellow")
        }
    }

    @objc private func optionSelected(_ sender: UIButton) {
        guard let phoneme = currentPhoneme else { return }

        let selectedLetter = sender.title(for: .normal) ?? ""
        let isCorrect = selectedLetter == phoneme.letter

        // Disable all buttons
        optionButtons.forEach { $0.isEnabled = false }

        if isCorrect {
            correctAnswers += 1
            sender.backgroundColor = UIColor.systemGreen
            speak(text: "Correct! Great job!", rate: 0.4)
            animateCorrectAnswer(sender)

            // Track progress
            DataManager.shared.recordWordAttempt(word: phoneme.letter, correct: true)
        } else {
            sender.backgroundColor = UIColor.systemRed

            // Highlight correct answer
            for button in optionButtons {
                if button.title(for: .normal) == phoneme.letter {
                    button.backgroundColor = UIColor.systemGreen
                    break
                }
            }

            speak(text: "Try again! The correct letter is \(phoneme.letter)", rate: 0.4)
            animateIncorrectAnswer(sender)
        }

        // Move to next round after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.nextRound()
        }
    }

    private func endGame() {
        // Hide game elements
        optionButtons.forEach { $0.isHidden = true }
        soundButton.isHidden = true
        instructionLabel.text = "Game Complete!"

        // Show final score
        let accuracy = Double(correctAnswers) / Double(roundsPerGame)
        let stars = Int32(accuracy * 5.0) // Max 5 stars

        scoreLabel.text = "You got \(correctAnswers) out of \(roundsPerGame) correct! 🌟 \(stars) stars earned!"

        // Award stars
        DataManager.shared.updateStars(stars)

        // End session
        if let session = gameSession {
            DataManager.shared.endGameSession(session, starsEarned: stars, wordsPracticed: [currentPhoneme?.letter ?? ""], successRate: accuracy)
        }

        // Show completion animation
        showCompletionAnimation()

        // Add finish button
        let finishButton = UIButton(frame: CGRect(x: view.center.x - 75, y: scoreLabel.frame.maxY + 20, width: 150, height: 60))
        finishButton.setTitle("🏠 Back Home", for: .normal)
        finishButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        finishButton.backgroundColor = UIColor(named: "PastelGreen")
        finishButton.layer.cornerRadius = 15
        finishButton.layer.shadowColor = UIColor.black.cgColor
        finishButton.layer.shadowOpacity = 0.2
        finishButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        finishButton.layer.shadowRadius = 8
        finishButton.addTarget(self, action: #selector(finishGame), for: .touchUpInside)
        view.addSubview(finishButton)
    }

    @objc private func finishGame() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Animations
    private func animateCorrectAnswer(_ button: UIButton) {
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: [], animations: {
            button.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        })

        // Add success particles in SpriteKit scene
        if let scene = gameSceneView.scene as? PhonemeGameScene {
            scene.showSuccessParticles()
        }
    }

    private func animateIncorrectAnswer(_ button: UIButton) {
        // Shake animation
        let shakeAnimation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shakeAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
        shakeAnimation.duration = 0.6
        shakeAnimation.values = [-20, 20, -20, 20, -10, 10, -5, 5, 0]
        button.layer.add(shakeAnimation, forKey: "shake")
    }

    private func showCompletionAnimation() {
        // Celebration animation with stars
        for i in 0..<10 {
            let starView = createCelebrationStar()
            starView.frame.origin = CGPoint(
                x: CGFloat.random(in: 50...view.bounds.width - 50),
                y: view.bounds.height + 50
            )
            view.addSubview(starView)

            UIView.animate(withDuration: 2.0, delay: Double(i) * 0.1, options: [.curveEaseOut], animations: {
                starView.frame.origin.y = -50
                starView.alpha = 0
            }) { _ in
                starView.removeFromSuperview()
            }
        }
    }

    private func createCelebrationStar() -> UIView {
        let starView = UIView(frame: CGRect(x: 0, y: 0, width: 30, height: 30))
        starView.backgroundColor = UIColor.systemYellow
        starView.layer.cornerRadius = 15

        // Create star shape
        let starPath = UIBezierPath()
        starPath.move(to: CGPoint(x: 15, y: 0))
        for i in 0..<5 {
            let angle = Double(i) * 4.0 * .pi / 5.0
            let outerPoint = CGPoint(
                x: 15 + 15 * sin(angle),
                y: 15 - 15 * cos(angle)
            )
            starPath.addLine(to: outerPoint)

            let innerAngle = angle + 2.0 * .pi / 10.0
            let innerPoint = CGPoint(
                x: 15 + 6 * sin(innerAngle),
                y: 15 - 6 * cos(innerAngle)
            )
            starPath.addLine(to: innerPoint)
        }
        starPath.close()

        let starLayer = CAShapeLayer()
        starLayer.path = starPath.cgPath
        starLayer.fillColor = UIColor.systemYellow.cgColor
        starView.layer.mask = starLayer

        return starView
    }

    // MARK: - Helper Methods
    private func updateUI() {
        scoreLabel.text = "Round \(currentRound) of \(roundsPerGame) • \(correctAnswers) correct"
    }

    private func speak(text: String, rate: Float = 0.5) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        utterance.pitchMultiplier = 1.2
        utterance.volume = 0.8
        speechSynthesizer.speak(utterance)
    }

    // MARK: - Accessibility
    private func setupAccessibility() {
        view.accessibilityLabel = "Phoneme Matching Game"
        view.accessibilityHint = "Match sounds to letters"

        soundButton.accessibilityLabel = "Play sound button"
        soundButton.accessibilityHint = "Tap to hear the phoneme sound"

        for (index, button) in optionButtons.enumerated() {
            button.accessibilityLabel = "Option \(index + 1)"
            button.accessibilityHint = "Tap to select this letter"
        }

        backButton.accessibilityLabel = "Back to adventure hub"
        backButton.accessibilityHint = "Return to the main menu"
    }
}

// MARK: - SpriteKit Game Scene
class PhonemeGameScene: SKScene {

    private var currentPhonemeNode: SKNode?

    override func didMove(to view: SKView) {
        backgroundColor = .clear
        setupScene()
    }

    private func setupScene() {
        // Add some background elements
        addBackgroundElements()
    }

    private func addBackgroundElements() {
        // Add animated clouds or other elements
        for i in 0..<3 {
            let cloud = SKShapeNode(circleOfRadius: 30)
            cloud.fillColor = UIColor.white.withAlphaComponent(0.5)
            cloud.strokeColor = .clear
            cloud.position = CGPoint(x: size.width * 0.2 * CGFloat(i + 1), y: size.height * 0.7)
            addChild(cloud)

            // Animate cloud
            let moveUp = SKAction.moveBy(x: 0, y: 10, duration: 2.0)
            let moveDown = SKAction.moveBy(x: 0, y: -10, duration: 2.0)
            let sequence = SKAction.sequence([moveUp, moveDown])
            cloud.run(SKAction.repeatForever(sequence))
        }
    }

    func showPhoneme(_ phoneme: PhonemeData) {
        // Remove previous phoneme
        currentPhonemeNode?.removeFromSuperview()

        // Create new phoneme display
        let phonemeNode = SKNode()

        // Letter display
        let letterLabel = SKLabelNode(text: phoneme.letter)
        letterLabel.fontSize = 60
        letterLabel.fontColor = UIColor(named: "PastelBlue")
        letterLabel.fontName = "Helvetica-Bold"
        letterLabel.position = CGPoint(x: size.width / 2, y: size.height / 2)
        phonemeNode.addChild(letterLabel)

        // Add visual representation if available
        if let imageName = phoneme.imageName {
            let imageNode = SKSpriteNode(imageNamed: imageName)
            imageNode.size = CGSize(width: 80, height: 80)
            imageNode.position = CGPoint(x: size.width / 2, y: size.height / 2 - 80)
            phonemeNode.addChild(imageNode)
        }

        addChild(phonemeNode)
        currentPhonemeNode = phonemeNode

        // Animate entrance
        phonemeNode.setScale(0)
        let scaleAction = SKAction.scale(to: 1.0, duration: 0.5)
        scaleAction.timingMode = .easeOut
        phonemeNode.run(scaleAction)
    }

    func showSuccessParticles() {
        // Add particle effect for correct answers
        for _ in 0..<8 {
            let particle = SKShapeNode(circleOfRadius: 3)
            particle.fillColor = UIColor.systemGreen
            particle.strokeColor = .clear
            particle.position = CGPoint(
                x: size.width / 2 + CGFloat.random(in: -50...50),
                y: size.height / 2 + CGFloat.random(in: -50...50)
            )
            addChild(particle)

            // Animate particle
            let moveAction = SKAction.moveBy(x: CGFloat.random(in: -100...100), y: 100, duration: 1.0)
            let fadeAction = SKAction.fadeOut(withDuration: 1.0)
            let group = SKAction.group([moveAction, fadeAction])
            let removeAction = SKAction.removeFromParent()
            let sequence = SKAction.sequence([group, removeAction])
            particle.run(sequence)
        }
    }
}

// MARK: - Phoneme Data Model
struct PhonemeData {
    let letter: String
    let soundDescription: String
    let imageName: String?
    let examples: [String]

    static let samplePhonemes = [
        PhonemeData(letter: "A", soundDescription: "/a/ as in apple", imageName: "apple", examples: ["apple", "ant", "cat"]),
        PhonemeData(letter: "B", soundDescription: "/b/ as in ball", imageName: "ball", examples: ["ball", "bee", "bear"]),
        PhonemeData(letter: "C", soundDescription: "/c/ as in cat", imageName: "cat", examples: ["cat", "car", "cup"]),
        PhonemeData(letter: "D", soundDescription: "/d/ as in dog", imageName: "dog", examples: ["dog", "duck", "door"]),
        PhonemeData(letter: "E", soundDescription: "/e/ as in elephant", imageName: "elephant", examples: ["elephant", "egg", "eye"]),
        PhonemeData(letter: "F", soundDescription: "/f/ as in fish", imageName: "fish", examples: ["fish", "frog", "fox"]),
        PhonemeData(letter: "G", soundDescription: "/g/ as in goat", imageName: "goat", examples: ["goat", "girl", "gift"]),
        PhonemeData(letter: "H", soundDescription: "/h/ as in house", imageName: "house", examples: ["house", "hat", "hen"]),
        PhonemeData(letter: "I", soundDescription: "/i/ as in igloo", imageName: "igloo", examples: ["igloo", "ice", "ink"]),
        PhonemeData(letter: "J", soundDescription: "/j/ as in jump", imageName: "jump", examples: ["jump", "jam", "jar"]),
        PhonemeData(letter: "K", soundDescription: "/k/ as in kite", imageName: "kite", examples: ["kite", "king", "key"]),
        PhonemeData(letter: "L", soundDescription: "/l/ as in lion", imageName: "lion", examples: ["lion", "lamp", "leaf"]),
        PhonemeData(letter: "M", soundDescription: "/m/ as in monkey", imageName: "monkey", examples: ["monkey", "moon", "mouse"]),
        PhonemeData(letter: "N", soundDescription: "/n/ as in nest", imageName: "nest", examples: ["nest", "nose", "net"]),
        PhonemeData(letter: "O", soundDescription: "/o/ as in octopus", imageName: "octopus", examples: ["octopus", "orange", "owl"]),
        PhonemeData(letter: "P", soundDescription: "/p/ as in pig", imageName: "pig", examples: ["pig", "pen", "pan"]),
        PhonemeData(letter: "Q", soundDescription: "/q/ as in queen", imageName: "queen", examples: ["queen", "quiet", "quick"]),
        PhonemeData(letter: "R", soundDescription: "/r/ as in rabbit", imageName: "rabbit", examples: ["rabbit", "rose", "ring"]),
        PhonemeData(letter: "S", soundDescription: "/s/ as in sun", imageName: "sun", examples: ["sun", "snake", "star"]),
        PhonemeData(letter: "T", soundDescription: "/t/ as in tiger", imageName: "tiger", examples: ["tiger", "tree", "toy"]),
        PhonemeData(letter: "U", soundDescription: "/u/ as in umbrella", imageName: "umbrella", examples: ["umbrella", "up", "unicorn"]),
        PhonemeData(letter: "V", soundDescription: "/v/ as in van", imageName: "van", examples: ["van", "violet", "vest"]),
        PhonemeData(letter: "W", soundDescription: "/w/ as in whale", imageName: "whale", examples: ["whale", "wagon", "wind"]),
        PhonemeData(letter: "X", soundDescription: "/x/ as in x-ray", imageName: "xray", examples: ["x-ray", "box", "fox"]),
        PhonemeData(letter: "Y", soundDescription: "/y/ as in yellow", imageName: "yellow", examples: ["yellow", "yarn", "yes"]),
        PhonemeData(letter: "Z", soundDescription: "/z/ as in zebra", imageName: "zebra", examples: ["zebra", "zip", "zoo"])
    ]
}
