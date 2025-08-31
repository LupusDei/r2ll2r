//
//  StoryBuilderViewController.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import UIKit
import AVFoundation

class StoryBuilderViewController: UIViewController {

    // MARK: - Properties
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var storyElements: [StoryElement] = []
    private var storySlots: [UIView] = []
    private var elementPalette: UIView!
    private var storyCanvas: UIView!
    private var narrationButton: UIButton!
    private var clearButton: UIButton!
    private var finishButton: UIButton!
    private var instructionLabel: UILabel!

    // Story data
    private let currentStory = StoryTemplate.sampleStories[0] // Start with first story
    private var placedElements: [StoryElement?] = [nil, nil, nil] // 3 slots for elements
    private var currentSession: GameSession?

    // Drag and drop
    private var draggedElement: StoryElement?
    private var dragOffset: CGPoint = .zero

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupStoryElements()
        setupAccessibility()
        startGameSession()
        playInstructions()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        speechSynthesizer.stopSpeaking(at: .immediate)
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(named: "PastelYellow")

        // Background pattern
        setupBackgroundPattern()

        // Instruction label
        setupInstructionLabel()

        // Story canvas (where elements are placed)
        setupStoryCanvas()

        // Element palette (draggable elements)
        setupElementPalette()

        // Control buttons
        setupControlButtons()

        // Back button
        setupBackButton()
    }

    private func setupBackgroundPattern() {
        // Add subtle pattern for visual interest
        let patternView = UIView(frame: view.bounds)
        patternView.backgroundColor = .clear

        // Add scattered clouds/shapes
        for _ in 0..<15 {
            let shapeView = createCloudShape()
            shapeView.frame.origin = CGPoint(
                x: CGFloat.random(in: 0...view.bounds.width - 50),
                y: CGFloat.random(in: 0...view.bounds.height - 50)
            )
            patternView.addSubview(shapeView)
        }

        view.addSubview(patternView)
        view.sendSubviewToBack(patternView)
    }

    private func createCloudShape() -> UIView {
        let cloudView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 25))
        cloudView.backgroundColor = UIColor.white.withAlphaComponent(0.3)
        cloudView.layer.cornerRadius = 12.5

        // Add smaller circles for cloud effect
        for i in 0..<3 {
            let smallCircle = UIView(frame: CGRect(x: 5 + i * 10, y: 5, width: 15, height: 15))
            smallCircle.backgroundColor = UIColor.white.withAlphaComponent(0.4)
            smallCircle.layer.cornerRadius = 7.5
            cloudView.addSubview(smallCircle)
        }

        return cloudView
    }

    private func setupInstructionLabel() {
        instructionLabel = UILabel(frame: CGRect(x: 20, y: 50, width: view.bounds.width - 40, height: 60))
        instructionLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        instructionLabel.textColor = UIColor(named: "PastelBlue")
        instructionLabel.textAlignment = .center
        instructionLabel.numberOfLines = 0
        instructionLabel.adjustsFontSizeToFitWidth = true
        instructionLabel.minimumScaleFactor = 0.8
        view.addSubview(instructionLabel)
    }

    private func setupStoryCanvas() {
        let canvasHeight: CGFloat = 200
        storyCanvas = UIView(frame: CGRect(
            x: 20,
            y: instructionLabel.frame.maxY + 20,
            width: view.bounds.width - 40,
            height: canvasHeight
        ))
        storyCanvas.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        storyCanvas.layer.cornerRadius = 15
        storyCanvas.layer.shadowColor = UIColor.black.cgColor
        storyCanvas.layer.shadowOpacity = 0.2
        storyCanvas.layer.shadowOffset = CGSize(width: 0, height: 4)
        storyCanvas.layer.shadowRadius = 8

        // Create story slots
        let slotWidth = (storyCanvas.bounds.width - 80) / 3 // 3 slots with spacing
        for i in 0..<3 {
            let slotX = 20 + CGFloat(i) * (slotWidth + 20)
            let slotView = createStorySlot(frame: CGRect(x: slotX, y: 20, width: slotWidth, height: canvasHeight - 40))
            storySlots.append(slotView)
            storyCanvas.addSubview(slotView)
        }

        view.addSubview(storyCanvas)
    }

    private func createStorySlot(frame: CGRect) -> UIView {
        let slotView = UIView(frame: frame)
        slotView.backgroundColor = UIColor.systemGray6
        slotView.layer.borderWidth = 2
        slotView.layer.borderColor = UIColor(named: "PastelBlue")?.cgColor
        slotView.layer.borderStyle = .dashed
        slotView.layer.cornerRadius = 10

        // Slot label
        let label = UILabel(frame: CGRect(x: 0, y: frame.height - 30, width: frame.width, height: 25))
        label.text = "Drop here"
        label.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        label.textColor = UIColor.gray
        label.textAlignment = .center
        slotView.addSubview(label)

        return slotView
    }

    private func setupElementPalette() {
        let paletteHeight: CGFloat = 120
        elementPalette = UIView(frame: CGRect(
            x: 20,
            y: storyCanvas.frame.maxY + 30,
            width: view.bounds.width - 40,
            height: paletteHeight
        ))
        elementPalette.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        elementPalette.layer.cornerRadius = 15
        elementPalette.layer.shadowColor = UIColor.black.cgColor
        elementPalette.layer.shadowOpacity = 0.2
        elementPalette.layer.shadowOffset = CGSize(width: 0, height: 4)
        elementPalette.layer.shadowRadius = 8

        // Palette title
        let titleLabel = UILabel(frame: CGRect(x: 20, y: 10, width: elementPalette.bounds.width - 40, height: 20))
        titleLabel.text = "Drag words and pictures to build your story!"
        titleLabel.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        titleLabel.textColor = UIColor(named: "PastelBlue")
        titleLabel.textAlignment = .center
        elementPalette.addSubview(titleLabel)

        view.addSubview(elementPalette)
    }

    private func setupControlButtons() {
        let buttonY = elementPalette.frame.maxY + 30
        let buttonWidth: CGFloat = 100
        let buttonHeight: CGFloat = 50
        let spacing: CGFloat = 20

        // Narration button
        narrationButton = createControlButton(
            title: "📖 Tell Story",
            frame: CGRect(x: 20, y: buttonY, width: buttonWidth, height: buttonHeight),
            action: #selector(narrateStory)
        )

        // Clear button
        clearButton = createControlButton(
            title: "🗑️ Clear",
            frame: CGRect(x: narrationButton.frame.maxX + spacing, y: buttonY, width: buttonWidth, height: buttonHeight),
            action: #selector(clearStory)
        )

        // Finish button
        finishButton = createControlButton(
            title: "✅ Finish",
            frame: CGRect(x: clearButton.frame.maxX + spacing, y: buttonY, width: buttonWidth, height: buttonHeight),
            action: #selector(finishStory)
        )
        finishButton.isEnabled = false
        finishButton.alpha = 0.5

        view.addSubview(narrationButton)
        view.addSubview(clearButton)
        view.addSubview(finishButton)
    }

    private func createControlButton(title: String, frame: CGRect, action: Selector) -> UIButton {
        let button = UIButton(frame: frame)
        button.setTitle(title, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        button.backgroundColor = UIColor(named: "PastelGreen")
        button.layer.cornerRadius = 10
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.2
        button.layer.shadowOffset = CGSize(width: 0, height: 2)
        button.layer.shadowRadius = 4
        button.addTarget(self, action: action, for: .touchUpInside)

        return button
    }

    private func setupBackButton() {
        let backButton = UIButton(frame: CGRect(x: 20, y: view.bounds.height - 80, width: 80, height: 40))
        backButton.setTitle("⬅️ Back", for: .normal)
        backButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        backButton.backgroundColor = UIColor.systemGray4
        backButton.layer.cornerRadius = 8
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        view.addSubview(backButton)
    }

    // MARK: - Story Setup
    private func setupStoryElements() {
        // Add draggable story elements to palette
        let elementSize: CGFloat = 80
        let spacing: CGFloat = 15
        let startX: CGFloat = 20
        var currentX = startX

        for element in currentStory.elements {
            let elementView = createDraggableElement(element: element, size: elementSize)
            elementView.frame.origin = CGPoint(x: currentX, y: 40)
            elementPalette.addSubview(elementView)
            storyElements.append(element)

            currentX += elementSize + spacing

            // Wrap to next line if needed
            if currentX + elementSize > elementPalette.bounds.width - 20 {
                currentX = startX
                elementView.frame.origin.y += elementSize + spacing
            }
        }
    }

    private func createDraggableElement(element: StoryElement, size: CGFloat) -> UIView {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: size, height: size))
        container.backgroundColor = element.color
        container.layer.cornerRadius = 12
        container.layer.shadowColor = UIColor.black.cgColor
        container.layer.shadowOpacity = 0.3
        container.layer.shadowOffset = CGSize(width: 0, height: 4)
        container.layer.shadowRadius = 6
        container.tag = storyElements.count // Use tag to identify element

        // Element icon/image
        if let imageName = element.imageName {
            let imageView = UIImageView(frame: CGRect(x: 10, y: 10, width: size - 20, height: size - 30))
            imageView.image = UIImage(systemName: imageName)
            imageView.tintColor = .white
            imageView.contentMode = .scaleAspectFit
            container.addSubview(imageView)
        }

        // Element text
        let label = UILabel(frame: CGRect(x: 5, y: size - 25, width: size - 10, height: 20))
        label.text = element.text
        label.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.adjustsFontSizeToFitWidth = true
        label.minimumScaleFactor = 0.8
        container.addSubview(label)

        // Add pan gesture for dragging
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handleDrag(_:)))
        container.addGestureRecognizer(panGesture)

        // Accessibility
        container.accessibilityLabel = "Story element: \(element.text)"
        container.accessibilityHint = "Drag this to add to your story"
        container.accessibilityTraits = .button

        return container
    }

    // MARK: - Drag and Drop
    @objc private func handleDrag(_ gesture: UIPanGestureRecognizer) {
        guard let draggedView = gesture.view else { return }

        switch gesture.state {
        case .began:
            startDrag(draggedView)
        case .changed:
            updateDrag(gesture, draggedView: draggedView)
        case .ended:
            endDrag(draggedView)
        default:
            break
        }
    }

    private func startDrag(_ view: UIView) {
        // Find the element being dragged
        if let elementIndex = storyElements.firstIndex(where: { $0.text == (view.subviews.last as? UILabel)?.text }) {
            draggedElement = storyElements[elementIndex]
        }

        // Visual feedback
        UIView.animate(withDuration: 0.2) {
            view.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
            view.alpha = 0.8
        }

        // Bring to front
        view.superview?.bringSubviewToFront(view)

        // Play sound
        playDragSound()
    }

    private func updateDrag(_ gesture: UIPanGestureRecognizer, draggedView: UIView) {
        let translation = gesture.translation(in: view)
        draggedView.center = CGPoint(
            x: draggedView.center.x + translation.x,
            y: draggedView.center.y + translation.y
        )
        gesture.setTranslation(.zero, in: view)
    }

    private func endDrag(_ draggedView: UIView) {
        // Check if dropped in a story slot
        var droppedInSlot = false

        for (index, slot) in storySlots.enumerated() {
            let slotFrame = view.convert(slot.frame, from: storyCanvas)
            if slotFrame.contains(draggedView.center) {
                placeElementInSlot(draggedElement!, slotIndex: index, draggedView: draggedView)
                droppedInSlot = true
                break
            }
        }

        if !droppedInSlot {
            // Return to palette
            returnToPalette(draggedView)
        }

        // Reset visual state
        UIView.animate(withDuration: 0.2) {
            draggedView.transform = .identity
            draggedView.alpha = 1.0
        }

        // Check if story is complete
        checkStoryComplete()
    }

    private func placeElementInSlot(_ element: StoryElement, slotIndex: Int, draggedView: UIView) {
        // Remove from current position
        draggedView.removeFromSuperview()

        // Create new element in slot
        let slot = storySlots[slotIndex]
        let elementView = createPlacedElement(element: element, frame: slot.bounds.insetBy(dx: 10, dy: 10))
        slot.addSubview(elementView)

        // Update placed elements
        placedElements[slotIndex] = element

        // Visual feedback
        animatePlacement(elementView)

        // Play success sound
        playSuccessSound()
    }

    private func createPlacedElement(element: StoryElement, frame: CGRect) -> UIView {
        let elementView = UIView(frame: frame)
        elementView.backgroundColor = element.color
        elementView.layer.cornerRadius = 8

        // Element content
        if let imageName = element.imageName {
            let imageView = UIImageView(frame: CGRect(x: 5, y: 5, width: frame.width - 10, height: frame.height - 25))
            imageView.image = UIImage(systemName: imageName)
            imageView.tintColor = .white
            imageView.contentMode = .scaleAspectFit
            elementView.addSubview(imageView)
        }

        let label = UILabel(frame: CGRect(x: 0, y: frame.height - 20, width: frame.width, height: 20))
        label.text = element.text
        label.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        elementView.addSubview(label)

        return elementView
    }

    private func returnToPalette(_ view: UIView) {
        // Animate back to palette
        UIView.animate(withDuration: 0.3, animations: {
            view.frame.origin = CGPoint(x: 20, y: 40) // Simplified return
        })
    }

    private func animatePlacement(_ view: UIView) {
        view.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: [], animations: {
            view.transform = .identity
        })
    }

    private func checkStoryComplete() {
        let isComplete = !placedElements.contains { $0 == nil }
        finishButton.isEnabled = isComplete
        finishButton.alpha = isComplete ? 1.0 : 0.5

        if isComplete {
            instructionLabel.text = "Great job! Your story is complete. Tap 'Finish' to hear the full story!"
            playSoundEffect("story_complete")
        }
    }

    // MARK: - Actions
    @objc private func narrateStory() {
        var storyText = "Your story: "

        for (index, element) in placedElements.enumerated() {
            if let element = element {
                storyText += element.text
                if index == 0 {
                    storyText += " "
                } else if index == 1 {
                    storyText += " "
                } else {
                    storyText += "."
                }
            }
        }

        if placedElements.contains(where: { $0 != nil }) {
            speak(text: storyText, rate: 0.4)
        } else {
            speak(text: "Add some words to your story first!", rate: 0.4)
        }
    }

    @objc private func clearStory() {
        // Clear all placed elements
        for slot in storySlots {
            for subview in slot.subviews {
                if subview.subviews.count > 1 { // Has content (not just label)
                    subview.removeFromSuperview()
                }
            }
        }

        placedElements = [nil, nil, nil]
        finishButton.isEnabled = false
        finishButton.alpha = 0.5
        instructionLabel.text = "Drag words and pictures to build your story!"

        playSoundEffect("clear")
    }

    @objc private func finishStory() {
        // Show comprehension questions
        let comprehensionVC = StoryComprehensionViewController(story: currentStory, placedElements: placedElements.compactMap { $0 })
        navigationController?.pushViewController(comprehensionVC, animated: true)

        // Award stars and track progress
        awardStars()
        endGameSession()
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Game Session Management
    private func startGameSession() {
        currentSession = DataManager.shared.startGameSession(activityType: "story_builder")
    }

    private func endGameSession() {
        if let session = currentSession {
            let starsEarned = calculateStarsEarned()
            let wordsPracticed = placedElements.compactMap { $0?.text }
            DataManager.shared.endGameSession(session, starsEarned: starsEarned, wordsPracticed: wordsPracticed, successRate: 1.0)
        }
    }

    private func awardStars() {
        let stars = calculateStarsEarned()
        DataManager.shared.updateStars(Int32(stars))

        // Show celebration
        showCelebration(stars: stars)
    }

    private func calculateStarsEarned() -> Int32 {
        var stars: Int32 = 0
        for element in placedElements {
            if element != nil {
                stars += 1
            }
        }
        return min(stars, 3) // Max 3 stars for completing story
    }

    private func showCelebration(stars: Int32) {
        let celebrationView = UIView(frame: view.bounds)
        celebrationView.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        view.addSubview(celebrationView)

        let starLabel = UILabel(frame: CGRect(x: 0, y: view.center.y - 50, width: view.bounds.width, height: 100))
        starLabel.text = "🌟 You earned \(stars) stars! 🌟"
        starLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        starLabel.textColor = .white
        starLabel.textAlignment = .center
        celebrationView.addSubview(starLabel)

        UIView.animate(withDuration: 2.0, delay: 1.0, options: [], animations: {
            celebrationView.alpha = 0
        }) { _ in
            celebrationView.removeFromSuperview()
        }
    }

    // MARK: - Audio & Accessibility
    private func playInstructions() {
        instructionLabel.text = "Drag words and pictures to build your story!"
        speak(text: "Let's build a story together! Drag the words and pictures from the bottom to the empty boxes above.", rate: 0.4)
    }

    private func speak(text: String, rate: Float = 0.5) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        utterance.pitchMultiplier = 1.2
        utterance.volume = 0.8
        speechSynthesizer.speak(utterance)
    }

    private func playDragSound() {
        AudioServicesPlaySystemSound(1105) // Simple sound
    }

    private func playSuccessSound() {
        AudioServicesPlaySystemSound(1054) // Success sound
    }

    private func playSoundEffect(_ effect: String) {
        // Different sounds for different effects
        switch effect {
        case "story_complete":
            AudioServicesPlaySystemSound(1025) // Celebration
        case "clear":
            AudioServicesPlaySystemSound(1106) // Clear sound
        default:
            AudioServicesPlaySystemSound(1104)
        }
    }

    private func setupAccessibility() {
        view.accessibilityLabel = "Story Builder"
        view.accessibilityHint = "Build stories by dragging words and pictures"

        storyCanvas.accessibilityLabel = "Story canvas"
        storyCanvas.accessibilityHint = "Drop story elements here"

        elementPalette.accessibilityLabel = "Story elements palette"
        elementPalette.accessibilityHint = "Drag elements from here to build your story"
    }
}

// MARK: - Story Data Models
struct StoryTemplate {
    let title: String
    let elements: [StoryElement]
    let comprehensionQuestions: [ComprehensionQuestion]

    static let sampleStories = [
        StoryTemplate(
            title: "The Cat's Adventure",
            elements: [
                StoryElement(text: "The", color: .systemBlue, imageName: nil),
                StoryElement(text: "cat", color: .systemOrange, imageName: "cat.fill"),
                StoryElement(text: "runs", color: .systemGreen, imageName: "figure.run"),
                StoryElement(text: "fast", color: .systemPurple, imageName: "speedometer"),
                StoryElement(text: "in", color: .systemBlue, imageName: nil),
                StoryElement(text: "the", color: .systemBlue, imageName: nil),
                StoryElement(text: "park", color: .systemGreen, imageName: "tree.fill")
            ],
            comprehensionQuestions: [
                ComprehensionQuestion(
                    question: "What does the cat do?",
                    options: ["runs", "sleeps", "eats"],
                    correctAnswer: 0
                ),
                ComprehensionQuestion(
                    question: "Where is the cat?",
                    options: ["home", "park", "school"],
                    correctAnswer: 1
                )
            ]
        )
    ]
}

struct StoryElement {
    let text: String
    let color: UIColor
    let imageName: String?
}

struct ComprehensionQuestion {
    let question: String
    let options: [String]
    let correctAnswer: Int
}
