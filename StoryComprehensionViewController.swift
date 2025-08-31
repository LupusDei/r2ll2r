//
//  StoryComprehensionViewController.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import UIKit
import AVFoundation

class StoryComprehensionViewController: UIViewController {

    // MARK: - Properties
    private let speechSynthesizer = AVSpeechSynthesizer()
    private let story: StoryTemplate
    private let placedElements: [StoryElement]
    private var currentQuestionIndex = 0
    private var correctAnswers = 0

    // UI Elements
    private var questionLabel: UILabel!
    private var answerButtons: [UIButton] = []
    private var progressView: UIProgressView!
    private var storySummaryLabel: UILabel!
    private var nextButton: UIButton!

    // MARK: - Initialization
    init(story: StoryTemplate, placedElements: [StoryElement]) {
        self.story = story
        self.placedElements = placedElements
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAccessibility()
        showCurrentQuestion()
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(named: "PastelYellow")

        // Story summary
        setupStorySummary()

        // Progress indicator
        setupProgressView()

        // Question area
        setupQuestionArea()

        // Answer buttons
        setupAnswerButtons()

        // Next button
        setupNextButton()
    }

    private func setupStorySummary() {
        storySummaryLabel = UILabel(frame: CGRect(x: 20, y: 60, width: view.bounds.width - 40, height: 80))
        storySummaryLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        storySummaryLabel.textColor = UIColor(named: "PastelBlue")
        storySummaryLabel.textAlignment = .center
        storySummaryLabel.numberOfLines = 0
        storySummaryLabel.adjustsFontSizeToFitWidth = true
        storySummaryLabel.minimumScaleFactor = 0.8

        // Build story summary text
        var storyText = "Your story: "
        for element in placedElements {
            storyText += element.text + " "
        }
        storySummaryLabel.text = storyText.trimmingCharacters(in: .whitespaces)

        view.addSubview(storySummaryLabel)
    }

    private func setupProgressView() {
        progressView = UIProgressView(frame: CGRect(x: 20, y: storySummaryLabel.frame.maxY + 20, width: view.bounds.width - 40, height: 4))
        progressView.progressTintColor = UIColor(named: "PastelGreen")
        progressView.trackTintColor = UIColor.systemGray4
        progressView.progress = 0.0
        view.addSubview(progressView)
    }

    private func setupQuestionArea() {
        questionLabel = UILabel(frame: CGRect(x: 20, y: progressView.frame.maxY + 30, width: view.bounds.width - 40, height: 100))
        questionLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        questionLabel.textColor = UIColor(named: "PastelBlue")
        questionLabel.textAlignment = .center
        questionLabel.numberOfLines = 0
        questionLabel.adjustsFontSizeToFitWidth = true
        questionLabel.minimumScaleFactor = 0.8
        view.addSubview(questionLabel)
    }

    private func setupAnswerButtons() {
        let buttonWidth: CGFloat = 140
        let buttonHeight: CGFloat = 80
        let spacing: CGFloat = 20
        let startY: CGFloat = questionLabel.frame.maxY + 40

        for i in 0..<3 {
            let row = i / 2
            let col = i % 2
            let x = 20 + CGFloat(col) * (buttonWidth + spacing)
            let y = startY + CGFloat(row) * (buttonHeight + spacing)

            let button = UIButton(frame: CGRect(x: x, y: y, width: buttonWidth, height: buttonHeight))
            button.backgroundColor = UIColor(named: "PastelGreen")
            button.layer.cornerRadius = 15
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOpacity = 0.2
            button.layer.shadowOffset = CGSize(width: 0, height: 4)
            button.layer.shadowRadius = 8
            button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
            button.titleLabel?.numberOfLines = 2
            button.titleLabel?.textAlignment = .center
            button.addTarget(self, action: #selector(answerSelected(_:)), for: .touchUpInside)
            button.tag = i

            answerButtons.append(button)
            view.addSubview(button)
        }
    }

    private func setupNextButton() {
        nextButton = UIButton(frame: CGRect(x: view.bounds.width - 120, y: view.bounds.height - 100, width: 100, height: 50))
        nextButton.setTitle("Next ➡️", for: .normal)
        nextButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        nextButton.backgroundColor = UIColor(named: "PastelBlue")
        nextButton.layer.cornerRadius = 10
        nextButton.layer.shadowColor = UIColor.black.cgColor
        nextButton.layer.shadowOpacity = 0.2
        nextButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        nextButton.layer.shadowRadius = 4
        nextButton.addTarget(self, action: #selector(nextQuestion), for: .touchUpInside)
        nextButton.isHidden = true
        view.addSubview(nextButton)
    }

    // MARK: - Question Flow
    private func showCurrentQuestion() {
        guard currentQuestionIndex < story.comprehensionQuestions.count else {
            showCompletion()
            return
        }

        let question = story.comprehensionQuestions[currentQuestionIndex]

        // Update progress
        let progress = Float(currentQuestionIndex) / Float(story.comprehensionQuestions.count)
        progressView.setProgress(progress, animated: true)

        // Show question
        questionLabel.text = question.question

        // Show answer options
        for (index, button) in answerButtons.enumerated() {
            if index < question.options.count {
                button.setTitle(question.options[index], for: .normal)
                button.isEnabled = true
                button.alpha = 1.0
                button.backgroundColor = UIColor(named: "PastelGreen")
            } else {
                button.isHidden = true
            }
        }

        // Hide next button
        nextButton.isHidden = true

        // Speak question
        speak(text: question.question, rate: 0.4)
    }

    @objc private func answerSelected(_ sender: UIButton) {
        let question = story.comprehensionQuestions[currentQuestionIndex]
        let selectedAnswer = sender.tag

        // Disable all buttons
        answerButtons.forEach { $0.isEnabled = false }

        // Check if correct
        if selectedAnswer == question.correctAnswer {
            correctAnswers += 1
            sender.backgroundColor = UIColor.systemGreen
            speak(text: "Correct! Great job!", rate: 0.4)
            animateCorrectAnswer(sender)
        } else {
            sender.backgroundColor = UIColor.systemRed
            let correctButton = answerButtons[question.correctAnswer]
            correctButton.backgroundColor = UIColor.systemGreen
            speak(text: "That's close! The correct answer is \(question.options[question.correctAnswer])", rate: 0.4)
            animateIncorrectAnswer(sender, correctButton: correctButton)
        }

        // Show next button after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.nextButton.isHidden = false
        }
    }

    @objc private func nextQuestion() {
        currentQuestionIndex += 1
        showCurrentQuestion()
    }

    private func showCompletion() {
        // Hide question elements
        questionLabel.isHidden = true
        answerButtons.forEach { $0.isHidden = true }
        progressView.isHidden = true
        nextButton.isHidden = true

        // Show completion message
        let completionLabel = UILabel(frame: CGRect(x: 20, y: questionLabel.frame.minY, width: view.bounds.width - 40, height: 100))
        completionLabel.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        completionLabel.textColor = UIColor(named: "PastelBlue")
        completionLabel.textAlignment = .center
        completionLabel.numberOfLines = 0

        let score = correctAnswers
        let total = story.comprehensionQuestions.count
        completionLabel.text = "Story Complete!\nYou got \(score) out of \(total) questions right!"

        view.addSubview(completionLabel)

        // Add finish button
        let finishButton = UIButton(frame: CGRect(x: view.center.x - 75, y: completionLabel.frame.maxY + 40, width: 150, height: 60))
        finishButton.setTitle("🏠 Back Home", for: .normal)
        finishButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        finishButton.backgroundColor = UIColor(named: "PastelGreen")
        finishButton.layer.cornerRadius = 15
        finishButton.layer.shadowColor = UIColor.black.cgColor
        finishButton.layer.shadowOpacity = 0.2
        finishButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        finishButton.layer.shadowRadius = 8
        finishButton.addTarget(self, action: #selector(finishComprehension), for: .touchUpInside)
        view.addSubview(finishButton)

        // Speak completion
        speak(text: "Congratulations! You completed the story comprehension. You got \(score) out of \(total) questions correct. Great reading!", rate: 0.4)

        // Award bonus stars for comprehension
        awardComprehensionStars(score: score, total: total)
    }

    @objc private func finishComprehension() {
        // Return to adventure hub
        if let navigationController = navigationController {
            // Pop to adventure hub (should be second to last in stack)
            let viewControllers = navigationController.viewControllers
            if viewControllers.count >= 2 {
                navigationController.popToViewController(viewControllers[viewControllers.count - 3], animated: true)
            } else {
                navigationController.popToRootViewController(animated: true)
            }
        }
    }

    // MARK: - Animations
    private func animateCorrectAnswer(_ button: UIButton) {
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: [], animations: {
            button.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        })

        // Add sparkle effect
        addSparkleEffect(to: button)
    }

    private func animateIncorrectAnswer(_ incorrectButton: UIButton, correctButton: UIButton) {
        // Shake incorrect button
        let shakeAnimation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        shakeAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
        shakeAnimation.duration = 0.6
        shakeAnimation.values = [-20, 20, -20, 20, -10, 10, -5, 5, 0]
        incorrectButton.layer.add(shakeAnimation, forKey: "shake")

        // Highlight correct answer
        UIView.animate(withDuration: 0.5, delay: 0.3, options: [], animations: {
            correctButton.transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        })
    }

    private func addSparkleEffect(to view: UIView) {
        for _ in 0..<5 {
            let sparkle = UIView(frame: CGRect(x: 0, y: 0, width: 8, height: 8))
            sparkle.backgroundColor = .white
            sparkle.layer.cornerRadius = 4
            sparkle.center = CGPoint(
                x: view.center.x + CGFloat.random(in: -30...30),
                y: view.center.y + CGFloat.random(in: -30...30)
            )

            self.view.addSubview(sparkle)

            UIView.animate(withDuration: 1.0, delay: Double.random(in: 0...0.5), options: [], animations: {
                sparkle.alpha = 0
                sparkle.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            }) { _ in
                sparkle.removeFromSuperview()
            }
        }
    }

    // MARK: - Rewards & Progress
    private func awardComprehensionStars(score: Int, total: Int) {
        let accuracy = Double(score) / Double(total)
        let stars = Int32(accuracy * 3.0) // Max 3 stars for comprehension

        DataManager.shared.updateStars(stars)

        // Track comprehension progress
        for element in placedElements {
            DataManager.shared.recordWordAttempt(word: element.text, correct: accuracy >= 0.7)
        }

        // Show star celebration
        showStarCelebration(stars: stars)
    }

    private func showStarCelebration(stars: Int32) {
        let celebrationView = UIView(frame: view.bounds)
        celebrationView.backgroundColor = UIColor.black.withAlphaComponent(0.7)

        let starLabel = UILabel(frame: CGRect(x: 0, y: view.center.y - 50, width: view.bounds.width, height: 100))
        starLabel.text = "🌟 Comprehension Bonus!\nYou earned \(stars) stars! 🌟"
        starLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        starLabel.textColor = .white
        starLabel.textAlignment = .center
        starLabel.numberOfLines = 2
        celebrationView.addSubview(starLabel)

        view.addSubview(celebrationView)

        UIView.animate(withDuration: 2.0, delay: 1.5, options: [], animations: {
            celebrationView.alpha = 0
        }) { _ in
            celebrationView.removeFromSuperview()
        }
    }

    // MARK: - Audio & Accessibility
    private func speak(text: String, rate: Float = 0.5) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        utterance.pitchMultiplier = 1.2
        utterance.volume = 0.8
        speechSynthesizer.speak(utterance)
    }

    private func setupAccessibility() {
        view.accessibilityLabel = "Story Comprehension"
        view.accessibilityHint = "Answer questions about your story"

        storySummaryLabel.accessibilityLabel = "Your completed story"
        storySummaryLabel.accessibilityHint = "Summary of the story you built"

        questionLabel.accessibilityLabel = "Comprehension question"

        for (index, button) in answerButtons.enumerated() {
            button.accessibilityLabel = "Answer option \(index + 1)"
            button.accessibilityHint = "Tap to select this answer"
        }

        nextButton.accessibilityLabel = "Next question"
        nextButton.accessibilityHint = "Move to the next comprehension question"
    }
}
