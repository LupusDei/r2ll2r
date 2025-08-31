//
//  AdventureHubViewController.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import UIKit
import AVFoundation

class AdventureHubViewController: UIViewController {

    // MARK: - Properties
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var starCountLabel: UILabel!
    private var backgroundImageView: UIImageView!
    private var featureButtons: [UIButton] = []
    private var starGardenView: UIView!
    private var isParentMode = false

    // Feature button data
    private let features = [
        FeatureData(
            title: "Story Builder",
            subtitle: "Create fun stories!",
            iconName: "book.fill",
            color: UIColor.systemBlue,
            action: #selector(openStoryBuilder)
        ),
        FeatureData(
            title: "Sound Games",
            subtitle: "Match sounds & letters!",
            iconName: "waveform",
            color: UIColor.systemGreen,
            action: #selector(openPhonemeGames)
        ),
        FeatureData(
            title: "Word Hunt",
            subtitle: "Find hidden words!",
            iconName: "magnifyingglass",
            color: UIColor.systemOrange,
            action: #selector(openSightWords)
        ),
        FeatureData(
            title: "Story Quests",
            subtitle: "Answer story questions!",
            iconName: "questionmark.circle.fill",
            color: UIColor.systemPurple,
            action: #selector(openComprehension)
        )
    ]

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAccessibility()
        playWelcomeMessage()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateStarCount()
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(named: "PastelYellow")

        // Background setup (we'll create a gradient background)
        setupBackground()

        // Star garden display
        setupStarGarden()

        // Feature buttons grid
        setupFeatureButtons()

        // Parent mode toggle (hidden)
        setupParentModeToggle()
    }

    private func setupBackground() {
        // Create gradient background
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(named: "PastelBlue")!.cgColor,
            UIColor(named: "PastelGreen")!.cgColor,
            UIColor.white.cgColor
        ]
        gradientLayer.locations = [0.0, 0.5, 1.0]
        gradientLayer.frame = view.bounds
        view.layer.insertSublayer(gradientLayer, at: 0)

        // Add some decorative elements
        addDecorativeElements()
    }

    private func addDecorativeElements() {
        // Add floating stars and clouds for magical feel
        for i in 0..<8 {
            let starView = createStarView()
            starView.frame.origin = CGPoint(
                x: CGFloat.random(in: 50...view.bounds.width - 50),
                y: CGFloat.random(in: 100...view.bounds.height - 200)
            )
            view.addSubview(starView)

            // Animate stars gently
            animateStar(starView, delay: Double(i) * 0.5)
        }
    }

    private func createStarView() -> UIView {
        let starView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        starView.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        starView.layer.cornerRadius = 10

        // Create star shape using CAShapeLayer
        let starPath = UIBezierPath()
        starPath.move(to: CGPoint(x: 10, y: 0))
        for i in 0..<5 {
            let angle = Double(i) * 4.0 * .pi / 5.0
            let outerPoint = CGPoint(
                x: 10 + 10 * sin(angle),
                y: 10 - 10 * cos(angle)
            )
            starPath.addLine(to: outerPoint)

            let innerAngle = angle + 2.0 * .pi / 10.0
            let innerPoint = CGPoint(
                x: 10 + 4 * sin(innerAngle),
                y: 10 - 4 * cos(innerAngle)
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

    private func animateStar(_ starView: UIView, delay: Double) {
        UIView.animate(withDuration: 2.0, delay: delay, options: [.repeat, .autoreverse], animations: {
            starView.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
            starView.alpha = 0.6
        })
    }

    private func setupStarGarden() {
        starGardenView = UIView(frame: CGRect(x: 20, y: 40, width: view.bounds.width - 40, height: 120))
        starGardenView.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        starGardenView.layer.cornerRadius = 20
        starGardenView.layer.shadowColor = UIColor.black.cgColor
        starGardenView.layer.shadowOpacity = 0.2
        starGardenView.layer.shadowOffset = CGSize(width: 0, height: 4)
        starGardenView.layer.shadowRadius = 8

        // Star count label
        starCountLabel = UILabel(frame: CGRect(x: 20, y: 20, width: starGardenView.bounds.width - 40, height: 80))
        starCountLabel.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        starCountLabel.textColor = UIColor(named: "PastelBlue")
        starCountLabel.textAlignment = .center
        starCountLabel.adjustsFontSizeToFitWidth = true
        starCountLabel.minimumScaleFactor = 0.5

        starGardenView.addSubview(starCountLabel)
        view.addSubview(starGardenView)
    }

    private func setupFeatureButtons() {
        let buttonSize: CGFloat = 140
        let spacing: CGFloat = 30
        let startY: CGFloat = starGardenView.frame.maxY + 40
        let columns = 2
        let rows = 2

        for (index, feature) in features.enumerated() {
            let row = index / columns
            let col = index % columns

            let x = CGFloat(col) * (buttonSize + spacing) + (view.bounds.width - CGFloat(columns) * buttonSize - CGFloat(columns - 1) * spacing) / 2
            let y = startY + CGFloat(row) * (buttonSize + spacing)

            let button = createFeatureButton(feature: feature, frame: CGRect(x: x, y: y, width: buttonSize, height: buttonSize))
            featureButtons.append(button)
            view.addSubview(button)
        }
    }

    private func createFeatureButton(feature: FeatureData, frame: CGRect) -> UIButton {
        let button = UIButton(frame: frame)
        button.backgroundColor = feature.color
        button.layer.cornerRadius = 20
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowOpacity = 0.3
        button.layer.shadowOffset = CGSize(width: 0, height: 6)
        button.layer.shadowRadius = 10

        // Icon
        let iconSize: CGFloat = 50
        let iconImageView = UIImageView(frame: CGRect(
            x: (frame.width - iconSize) / 2,
            y: 20,
            width: iconSize,
            height: iconSize
        ))
        iconImageView.image = UIImage(systemName: feature.iconName)
        iconImageView.tintColor = .white
        iconImageView.contentMode = .scaleAspectFit
        button.addSubview(iconImageView)

        // Title label
        let titleLabel = UILabel(frame: CGRect(x: 10, y: iconImageView.frame.maxY + 10, width: frame.width - 20, height: 30))
        titleLabel.text = feature.title
        titleLabel.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.7
        button.addSubview(titleLabel)

        // Subtitle label
        let subtitleLabel = UILabel(frame: CGRect(x: 10, y: titleLabel.frame.maxY, width: frame.width - 20, height: 20))
        subtitleLabel.text = feature.subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        subtitleLabel.textColor = .white
        subtitleLabel.textAlignment = .center
        subtitleLabel.adjustsFontSizeToFitWidth = true
        subtitleLabel.minimumScaleFactor = 0.7
        button.addSubview(subtitleLabel)

        // Add target
        button.addTarget(self, action: feature.action, for: .touchUpInside)

        // Accessibility
        button.accessibilityLabel = "\(feature.title). \(feature.subtitle)"
        button.accessibilityHint = "Tap to start this activity"

        return button
    }

    private func setupParentModeToggle() {
        // Hidden button for parent mode - triple tap in bottom right corner
        let parentButton = UIButton(frame: CGRect(x: view.bounds.width - 100, y: view.bounds.height - 100, width: 80, height: 80))
        parentButton.backgroundColor = .clear
        parentButton.addTarget(self, action: #selector(toggleParentMode), for: .touchUpInside)

        // Triple tap gesture
        let tripleTap = UITapGestureRecognizer(target: self, action: #selector(toggleParentMode))
        tripleTap.numberOfTapsRequired = 3
        parentButton.addGestureRecognizer(tripleTap)

        view.addSubview(parentButton)
    }

    // MARK: - Actions
    @objc private func openStoryBuilder() {
        let storyBuilderVC = StoryBuilderViewController()
        navigationController?.pushViewController(storyBuilderVC, animated: true)
        playSoundEffect("button_press")
    }

    @objc private func openPhonemeGames() {
        let phonemeVC = PhonemeMatchingViewController()
        navigationController?.pushViewController(phonemeVC, animated: true)
        playSoundEffect("button_press")
    }

    @objc private func openSightWords() {
        let sightWordsVC = SightWordScavengerViewController()
        navigationController?.pushViewController(sightWordsVC, animated: true)
        playSoundEffect("button_press")
    }

    @objc private func openComprehension() {
        let comprehensionVC = ComprehensionQuestsViewController()
        navigationController?.pushViewController(comprehensionVC, animated: true)
        playSoundEffect("button_press")
    }

    @objc private func toggleParentMode() {
        isParentMode.toggle()
        if isParentMode {
            let parentVC = ParentDashboardViewController()
            navigationController?.pushViewController(parentVC, animated: true)
        }
    }

    // MARK: - Helper Methods
    private func updateStarCount() {
        let progress = DataManager.shared.getChildProgress()
        starCountLabel.text = "🌟 \(progress.totalStars) Magic Stars 🌟\nKeep learning and growing!"
    }

    private func playWelcomeMessage() {
        let welcomeText = "Welcome to Read Adventure! Choose an activity to start your learning journey."
        speak(text: welcomeText, rate: 0.4)
    }

    private func speak(text: String, rate: Float = 0.5) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        utterance.pitchMultiplier = 1.2 // Slightly higher pitch for child-friendly voice
        utterance.volume = 0.8

        speechSynthesizer.speak(utterance)
    }

    private func playSoundEffect(_ soundName: String) {
        // Simple sound effect using system sounds
        AudioServicesPlaySystemSound(1104) // Pop sound
    }

    // MARK: - Accessibility
    private func setupAccessibility() {
        view.accessibilityLabel = "Adventure Hub"
        view.accessibilityHint = "Main menu with reading activities"

        starGardenView.accessibilityLabel = "Star Garden"
        starGardenView.accessibilityHint = "Shows your collected magic stars"

        // Make sure all buttons are accessible
        for button in featureButtons {
            button.accessibilityTraits = .button
        }
    }
}

// MARK: - Feature Data Model
struct FeatureData {
    let title: String
    let subtitle: String
    let iconName: String
    let color: UIColor
    let action: Selector
}

// MARK: - Color Extensions
extension UIColor {
    static let pastelBlue = UIColor(red: 0.7, green: 0.9, blue: 1.0, alpha: 1.0)
    static let pastelGreen = UIColor(red: 0.7, green: 1.0, blue: 0.8, alpha: 1.0)
    static let pastelYellow = UIColor(red: 1.0, green: 1.0, blue: 0.8, alpha: 1.0)
    static let pastelPurple = UIColor(red: 0.9, green: 0.8, blue: 1.0, alpha: 1.0)
}
