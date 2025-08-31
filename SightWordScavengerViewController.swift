//
//  SightWordScavengerViewController.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import UIKit
import AVFoundation
import SceneKit

class SightWordScavengerViewController: UIViewController {

    // MARK: - Properties
    private let speechSynthesizer = AVSpeechSynthesizer()

    // Game state
    private var currentScene: SCNScene!
    private var sceneView: SCNView!
    private var foundWords: Set<String> = []
    private var totalWordsInScene = 0
    private var gameSession: GameSession?
    private var hintButton: UIButton!

    // UI Elements
    private var instructionLabel: UILabel!
    private var progressLabel: UILabel!
    private var wordCollectionView: UICollectionView!
    private var backButton: UIButton!
    private var sceneTitleLabel: UILabel!

    // Data
    private let sightWords = [
        "the", "and", "you", "it", "in", "said", "for", "up", "look", "is",
        "go", "we", "little", "down", "can", "see", "not", "one", "my", "me",
        "big", "went", "are", "come", "here", "this", "help", "too", "has", "play"
    ]

    private var currentSceneWords: [SightWordItem] = []

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupScene()
        setupAccessibility()
        startNewHunt()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        speechSynthesizer.stopSpeaking(at: .immediate)
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(named: "PastelGreen")

        // Scene title
        setupSceneTitle()

        // SceneKit view
        setupSceneView()

        // Instruction and progress
        setupInstructions()

        // Word collection view
        setupWordCollection()

        // Control buttons
        setupControlButtons()
    }

    private func setupSceneTitle() {
        sceneTitleLabel = UILabel(frame: CGRect(x: 20, y: 50, width: view.bounds.width - 40, height: 40))
        sceneTitleLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        sceneTitleLabel.textColor = UIColor(named: "PastelBlue")
        sceneTitleLabel.textAlignment = .center
        sceneTitleLabel.text = "🌳 Enchanted Garden Hunt 🌳"
        view.addSubview(sceneTitleLabel)
    }

    private func setupSceneView() {
        sceneView = SCNView(frame: CGRect(x: 20, y: sceneTitleLabel.frame.maxY + 10, width: view.bounds.width - 40, height: 250))
        sceneView.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        sceneView.layer.cornerRadius = 15
        sceneView.layer.shadowColor = UIColor.black.cgColor
        sceneView.layer.shadowOpacity = 0.2
        sceneView.layer.shadowOffset = CGSize(width: 0, height: 4)
        sceneView.layer.shadowRadius = 8

        // Configure SceneKit
        sceneView.autoenablesDefaultLighting = true
        sceneView.allowsCameraControl = false // We'll control the camera

        view.addSubview(sceneView)
    }

    private func setupInstructions() {
        instructionLabel = UILabel(frame: CGRect(x: 20, y: sceneView.frame.maxY + 20, width: view.bounds.width - 40, height: 50))
        instructionLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        instructionLabel.textColor = UIColor(named: "PastelBlue")
        instructionLabel.textAlignment = .center
        instructionLabel.numberOfLines = 2
        instructionLabel.adjustsFontSizeToFitWidth = true
        instructionLabel.minimumScaleFactor = 0.8
        view.addSubview(instructionLabel)

        progressLabel = UILabel(frame: CGRect(x: 20, y: instructionLabel.frame.maxY + 10, width: view.bounds.width - 40, height: 30))
        progressLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        progressLabel.textColor = UIColor.gray
        progressLabel.textAlignment = .center
        view.addSubview(progressLabel)
    }

    private func setupWordCollection() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 80, height: 60)
        layout.minimumInteritemSpacing = 10
        layout.minimumLineSpacing = 10

        wordCollectionView = UICollectionView(frame: CGRect(x: 20, y: progressLabel.frame.maxY + 20, width: view.bounds.width - 40, height: 80), collectionViewLayout: layout)
        wordCollectionView.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        wordCollectionView.layer.cornerRadius = 10
        wordCollectionView.register(SightWordCell.self, forCellWithReuseIdentifier: "SightWordCell")
        wordCollectionView.dataSource = self
        wordCollectionView.delegate = self
        view.addSubview(wordCollectionView)
    }

    private func setupControlButtons() {
        let buttonY = wordCollectionView.frame.maxY + 20

        // Hint button
        hintButton = UIButton(frame: CGRect(x: 20, y: buttonY, width: 100, height: 50))
        hintButton.setTitle("💡 Hint", for: .normal)
        hintButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        hintButton.backgroundColor = UIColor(named: "PastelYellow")
        hintButton.layer.cornerRadius = 10
        hintButton.layer.shadowColor = UIColor.black.cgColor
        hintButton.layer.shadowOpacity = 0.2
        hintButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        hintButton.layer.shadowRadius = 4
        hintButton.addTarget(self, action: #selector(showHint), for: .touchUpInside)
        view.addSubview(hintButton)

        // Back button
        backButton = UIButton(frame: CGRect(x: view.bounds.width - 100, y: buttonY, width: 80, height: 50))
        backButton.setTitle("⬅️ Back", for: .normal)
        backButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        backButton.backgroundColor = UIColor.systemGray4
        backButton.layer.cornerRadius = 8
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        view.addSubview(backButton)
    }

    // MARK: - SceneKit Setup
    private func setupScene() {
        currentScene = SCNScene()

        // Add camera
        let camera = SCNCamera()
        camera.usesOrthographicProjection = false
        camera.zNear = 0.1
        camera.zFar = 100

        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(x: 0, y: 5, z: 15)
        cameraNode.look(at: SCNVector3(x: 0, y: 0, z: 0))
        currentScene.rootNode.addChildNode(cameraNode)

        // Add lighting
        let light = SCNLight()
        light.type = .omni
        light.color = UIColor.white

        let lightNode = SCNNode()
        lightNode.light = light
        lightNode.position = SCNVector3(x: 10, y: 10, z: 10)
        currentScene.rootNode.addChildNode(lightNode)

        // Add ambient light
        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor.white.withAlphaComponent(0.4)

        let ambientNode = SCNNode()
        ambientNode.light = ambientLight
        currentScene.rootNode.addChildNode(ambientNode)

        // Add ground plane
        let ground = SCNFloor()
        ground.firstMaterial?.diffuse.contents = UIColor(named: "PastelGreen")
        ground.firstMaterial?.isDoubleSided = true

        let groundNode = SCNNode(geometry: ground)
        groundNode.position = SCNVector3(x: 0, y: -1, z: 0)
        currentScene.rootNode.addChildNode(groundNode)

        sceneView.scene = currentScene

        // Add tap gesture recognizer
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleSceneTap(_:)))
        sceneView.addGestureRecognizer(tapGesture)
    }

    private func populateScene() {
        // Clear existing words
        currentSceneWords.forEach { $0.node.removeFromParentNode() }
        currentSceneWords.removeAll()

        // Add garden elements (trees, flowers, etc.)
        addGardenElements()

        // Add sight words randomly placed
        let wordsToAdd = Array(sightWords.shuffled().prefix(8))
        totalWordsInScene = wordsToAdd.count

        for (index, word) in wordsToAdd.enumerated() {
            let wordItem = createSightWordItem(word: word, index: index)
            currentSceneWords.append(wordItem)
            currentScene.rootNode.addChildNode(wordItem.node)
        }

        // Update collection view
        wordCollectionView.reloadData()
    }

    private func addGardenElements() {
        // Add some trees
        for i in 0..<5 {
            let treeNode = createTreeNode()
            let angle = Float(i) * 2 * .pi / 5
            let radius: Float = 8
            treeNode.position = SCNVector3(
                x: cos(angle) * radius,
                y: 0,
                z: sin(angle) * radius
            )
            currentScene.rootNode.addChildNode(treeNode)
        }

        // Add flowers
        for _ in 0..<12 {
            let flowerNode = createFlowerNode()
            flowerNode.position = SCNVector3(
                x: Float.random(in: -10...10),
                y: 0,
                z: Float.random(in: -10...10)
            )
            currentScene.rootNode.addChildNode(flowerNode)
        }
    }

    private func createTreeNode() -> SCNNode {
        let trunkGeometry = SCNCylinder(radius: 0.3, height: 3)
        trunkGeometry.firstMaterial?.diffuse.contents = UIColor.brown

        let trunkNode = SCNNode(geometry: trunkGeometry)
        trunkNode.position = SCNVector3(x: 0, y: 1.5, z: 0)

        let leavesGeometry = SCNSphere(radius: 1.5)
        leavesGeometry.firstMaterial?.diffuse.contents = UIColor.systemGreen

        let leavesNode = SCNNode(geometry: leavesGeometry)
        leavesNode.position = SCNVector3(x: 0, y: 3, z: 0)

        let treeNode = SCNNode()
        treeNode.addChildNode(trunkNode)
        treeNode.addChildNode(leavesNode)

        return treeNode
    }

    private func createFlowerNode() -> SCNNode {
        let stemGeometry = SCNCylinder(radius: 0.05, height: 1)
        stemGeometry.firstMaterial?.diffuse.contents = UIColor.systemGreen

        let stemNode = SCNNode(geometry: stemGeometry)
        stemNode.position = SCNVector3(x: 0, y: 0.5, z: 0)

        let flowerGeometry = SCNSphere(radius: 0.3)
        flowerGeometry.firstMaterial?.diffuse.contents = UIColor.systemPink

        let flowerNode = SCNNode(geometry: flowerGeometry)
        flowerNode.position = SCNVector3(x: 0, y: 1, z: 0)

        let flowerGroup = SCNNode()
        flowerGroup.addChildNode(stemNode)
        flowerGroup.addChildNode(flowerNode)

        return flowerGroup
    }

    private func createSightWordItem(word: String, index: Int) -> SightWordItem {
        // Create a simple 3D text node
        let textGeometry = SCNText(string: word, extrusionDepth: 0.1)
        textGeometry.font = UIFont.systemFont(ofSize: 1, weight: .bold)
        textGeometry.firstMaterial?.diffuse.contents = UIColor(named: "PastelBlue")
        textGeometry.firstMaterial?.isDoubleSided = true

        let textNode = SCNNode(geometry: textGeometry)

        // Scale and position
        textNode.scale = SCNVector3(x: 0.5, y: 0.5, z: 0.5)

        // Random position on the ground
        let angle = Float.random(in: 0...(2 * .pi))
        let radius = Float.random(in: 3...8)
        textNode.position = SCNVector3(
            x: cos(angle) * radius,
            y: 0.5,
            z: sin(angle) * radius
        )

        // Rotate to face camera
        textNode.look(at: SCNVector3(x: 0, y: 5, z: 15))

        return SightWordItem(word: word, node: textNode, isFound: false)
    }

    // MARK: - Game Logic
    private func startNewHunt() {
        foundWords.removeAll()
        gameSession = DataManager.shared.startGameSession(activityType: "sight_words")
        populateScene()
        updateUI()
        speakInstructions()
    }

    private func updateUI() {
        instructionLabel.text = "Explore the garden and tap the sight words you find!"
        progressLabel.text = "Found \(foundWords.count) of \(totalWordsInScene) words"
        wordCollectionView.reloadData()
    }

    @objc private func handleSceneTap(_ gestureRecognize: UITapGestureRecognizer) {
        let location = gestureRecognize.location(in: sceneView)

        let hitResults = sceneView.hitTest(location, options: nil)

        for result in hitResults {
            // Check if we tapped on a word
            if let wordItem = currentSceneWords.first(where: { $0.node == result.node }) {
                if !wordItem.isFound {
                    foundWord(wordItem)
                    return
                }
            }
        }
    }

    private func foundWord(_ wordItem: SightWordItem) {
        wordItem.isFound = true
        foundWords.insert(wordItem.word)

        // Visual feedback
        animateWordFound(wordItem.node)

        // Audio feedback
        speak(text: wordItem.word, rate: 0.4)

        // Track progress
        DataManager.shared.recordWordAttempt(word: wordItem.word, correct: true)

        // Update UI
        updateUI()

        // Check if hunt is complete
        if foundWords.count == totalWordsInScene {
            completeHunt()
        }
    }

    private func animateWordFound(_ node: SCNNode) {
        // Scale animation
        let scaleUp = SCNAction.scale(to: 1.5, duration: 0.3)
        let scaleDown = SCNAction.scale(to: 1.0, duration: 0.3)
        let scaleSequence = SCNAction.sequence([scaleUp, scaleDown])

        // Color change
        let originalColor = node.geometry?.firstMaterial?.diffuse.contents as? UIColor
        let colorAction = SCNAction.customAction(duration: 0.6) { (node, elapsedTime) in
            if elapsedTime < 0.3 {
                node.geometry?.firstMaterial?.diffuse.contents = UIColor.systemGreen
            } else {
                node.geometry?.firstMaterial?.diffuse.contents = originalColor
            }
        }

        let group = SCNAction.group([scaleSequence, colorAction])
        node.runAction(group)

        // Add sparkle effect
        addSparkleEffect(at: node.position)
    }

    private func addSparkleEffect(at position: SCNVector3) {
        for _ in 0..<5 {
            let particleGeometry = SCNSphere(radius: 0.05)
            particleGeometry.firstMaterial?.diffuse.contents = UIColor.systemYellow
            particleGeometry.firstMaterial?.emission.contents = UIColor.systemYellow

            let particleNode = SCNNode(geometry: particleGeometry)
            particleNode.position = SCNVector3(
                x: position.x + Float.random(in: -0.5...0.5),
                y: position.y + Float.random(in: 0...1),
                z: position.z + Float.random(in: -0.5...0.5)
            )

            currentScene.rootNode.addChildNode(particleNode)

            // Animate particle
            let moveUp = SCNAction.moveBy(x: 0, y: 2, z: 0, duration: 1.0)
            let fadeOut = SCNAction.fadeOut(duration: 1.0)
            let remove = SCNAction.removeFromParentNode()
            let sequence = SCNAction.sequence([SCNAction.group([moveUp, fadeOut]), remove])

            particleNode.runAction(sequence)
        }
    }

    @objc private func showHint() {
        // Find an unfound word and highlight it
        if let unfoundWord = currentSceneWords.first(where: { !$0.isFound }) {
            // Highlight the word
            let highlightAction = SCNAction.customAction(duration: 2.0) { (node, elapsedTime) in
                let intensity = sin(elapsedTime * 10) * 0.5 + 0.5
                node.geometry?.firstMaterial?.emission.contents = UIColor.white.withAlphaComponent(intensity)
            }
            unfoundWord.node.runAction(highlightAction)

            // Speak hint
            speak(text: "Look for the word \(unfoundWord.word)", rate: 0.4)

            // Disable hint button temporarily
            hintButton.isEnabled = false
            hintButton.alpha = 0.5
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                self.hintButton.isEnabled = true
                self.hintButton.alpha = 1.0
            }
        }
    }

    private func completeHunt() {
        // Calculate stars based on words found
        let stars = Int32(foundWords.count)
        DataManager.shared.updateStars(stars)

        // End session
        if let session = gameSession {
            DataManager.shared.endGameSession(session, starsEarned: stars, wordsPracticed: Array(foundWords), successRate: 1.0)
        }

        // Show completion
        showCompletionCelebration(stars: stars)

        // Add finish button
        let finishButton = UIButton(frame: CGRect(x: view.center.x - 75, y: backButton.frame.minY - 70, width: 150, height: 60))
        finishButton.setTitle("🏠 Back Home", for: .normal)
        finishButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        finishButton.backgroundColor = UIColor(named: "PastelGreen")
        finishButton.layer.cornerRadius = 15
        finishButton.layer.shadowColor = UIColor.black.cgColor
        finishButton.layer.shadowOpacity = 0.2
        finishButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        finishButton.layer.shadowRadius = 8
        finishButton.addTarget(self, action: #selector(finishHunt), for: .touchUpInside)
        view.addSubview(finishButton)
    }

    private func showCompletionCelebration(stars: Int32) {
        instructionLabel.text = "🎉 Hunt Complete! You found all the words! 🎉"
        progressLabel.text = "Earned \(stars) magic stars!"

        // Celebration animation
        for i in 0..<15 {
            let confetti = createConfetti()
            confetti.frame.origin = CGPoint(
                x: CGFloat.random(in: 0...view.bounds.width),
                y: -20
            )
            view.addSubview(confetti)

            UIView.animate(withDuration: 3.0, delay: Double(i) * 0.1, options: [], animations: {
                confetti.frame.origin.y = self.view.bounds.height + 20
                confetti.alpha = 0
            }) { _ in
                confetti.removeFromSuperview()
            }
        }

        speak(text: "Congratulations! You found all the sight words! You earned \(stars) magic stars!", rate: 0.4)
    }

    private func createConfetti() -> UIView {
        let confetti = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 8))
        confetti.backgroundColor = UIColor.randomPastelColor()
        confetti.layer.cornerRadius = 4
        return confetti
    }

    @objc private func finishHunt() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Audio
    private func speakInstructions() {
        speak(text: "Welcome to the enchanted garden! Tap the sight words you find to collect them. Look around and explore!", rate: 0.4)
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
        view.accessibilityLabel = "Sight Word Scavenger"
        view.accessibilityHint = "Find and collect sight words in the garden"

        sceneView.accessibilityLabel = "Interactive garden scene"
        sceneView.accessibilityHint = "Tap to find sight words"

        wordCollectionView.accessibilityLabel = "Word collection"
        wordCollectionView.accessibilityHint = "Shows the words you've found"

        hintButton.accessibilityLabel = "Get hint"
        hintButton.accessibilityHint = "Highlights a word to find"

        backButton.accessibilityLabel = "Back to adventure hub"
        backButton.accessibilityHint = "Return to the main menu"
    }
}

// MARK: - Collection View Data Source & Delegate
extension SightWordScavengerViewController: UICollectionViewDataSource, UICollectionViewDelegate {

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return totalWordsInScene
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SightWordCell", for: indexPath) as! SightWordCell

        if indexPath.item < currentSceneWords.count {
            let wordItem = currentSceneWords[indexPath.item]
            cell.configure(with: wordItem.word, isFound: wordItem.isFound)
        }

        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.item < currentSceneWords.count {
            let wordItem = currentSceneWords[indexPath.item]
            if wordItem.isFound {
                // Speak the word when tapped in collection
                speak(text: wordItem.word, rate: 0.4)
            }
        }
    }
}

// MARK: - Custom Collection View Cell
class SightWordCell: UICollectionViewCell {

    private var wordLabel: UILabel!
    private var backgroundView: UIView!

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupCell()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupCell() {
        backgroundView = UIView(frame: bounds.insetBy(dx: 5, dy: 5))
        backgroundView.layer.cornerRadius = 8
        backgroundView.layer.shadowColor = UIColor.black.cgColor
        backgroundView.layer.shadowOpacity = 0.2
        backgroundView.layer.shadowOffset = CGSize(width: 0, height: 2)
        backgroundView.layer.shadowRadius = 4
        addSubview(backgroundView)

        wordLabel = UILabel(frame: backgroundView.bounds)
        wordLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        wordLabel.textAlignment = .center
        wordLabel.adjustsFontSizeToFitWidth = true
        wordLabel.minimumScaleFactor = 0.8
        backgroundView.addSubview(wordLabel)
    }

    func configure(with word: String, isFound: Bool) {
        wordLabel.text = word
        if isFound {
            backgroundView.backgroundColor = UIColor.systemGreen
            wordLabel.textColor = .white
        } else {
            backgroundView.backgroundColor = UIColor.lightGray
            wordLabel.textColor = .darkGray
        }
    }
}

// MARK: - Sight Word Item Model
struct SightWordItem {
    let word: String
    let node: SCNNode
    var isFound: Bool
}

// MARK: - UIColor Extension
extension UIColor {
    static func randomPastelColor() -> UIColor {
        let hue = CGFloat.random(in: 0...1)
        return UIColor(hue: hue, saturation: 0.3, brightness: 0.9, alpha: 1.0)
    }
}
