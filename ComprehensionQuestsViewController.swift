//
//  ComprehensionQuestsViewController.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import UIKit
import AVFoundation

class ComprehensionQuestsViewController: UIViewController {

    // MARK: - Properties
    private let speechSynthesizer = AVSpeechSynthesizer()

    // Story data
    private var currentStory: ComprehensionStory!
    private var currentQuestionIndex = 0
    private var correctAnswers = 0
    private var gameSession: GameSession?

    // UI Elements
    private var storyCardView: UIView!
    private var storyTextLabel: UILabel!
    private var storyImageView: UIImageView!
    private var playStoryButton: UIButton!
    private var questionView: UIView!
    private var questionLabel: UILabel!
    private var answerButtons: [UIButton] = []
    private var progressView: UIProgressView!
    private var scoreLabel: UILabel!
    private var backButton: UIButton!
    private var nextButton: UIButton!

    // Animation
    private var storyCardAnimator: UIViewPropertyAnimator?

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupAccessibility()
        startNewQuest()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        speechSynthesizer.stopSpeaking(at: .immediate)
        storyCardAnimator?.stopAnimation(true)
    }

    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = UIColor(named: "PastelPurple")

        // Background pattern
        setupBackgroundPattern()

        // Story card
        setupStoryCard()

        // Question area
        setupQuestionArea()

        // Progress and controls
        setupProgressAndControls()
    }

    private func setupBackgroundPattern() {
        // Add floating storybook elements
        for i in 0..<8 {
            let bookIcon = createBookIcon()
            bookIcon.frame.origin = CGPoint(
                x: CGFloat.random(in: 20...view.bounds.width - 60),
                y: CGFloat.random(in: 80...view.bounds.height - 200)
            )
            view.addSubview(bookIcon)

            // Gentle floating animation
            animateBookIcon(bookIcon, delay: Double(i) * 0.8)
        }
    }

    private func createBookIcon() -> UIView {
        let bookView = UIView(frame: CGRect(x: 0, y: 0, width: 40, height: 50))
        bookView.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        bookView.layer.cornerRadius = 3
        bookView.layer.shadowColor = UIColor.black.cgColor
        bookView.layer.shadowOpacity = 0.2
        bookView.layer.shadowOffset = CGSize(width: 2, height: 2)
        bookView.layer.shadowRadius = 4

        // Book pages
        let pagesView = UIView(frame: CGRect(x: 5, y: 5, width: 25, height: 40))
        pagesView.backgroundColor = UIColor.systemGray6
        pagesView.layer.cornerRadius = 1
        bookView.addSubview(pagesView)

        // Book lines (representing text)
        for i in 0..<4 {
            let line = UIView(frame: CGRect(x: 2, y: 8 + i * 8, width: 21, height: 2))
            line.backgroundColor = UIColor.gray.withAlphaComponent(0.6)
            pagesView.addSubview(line)
        }

        return bookView
    }

    private func animateBookIcon(_ icon: UIView, delay: Double) {
        UIView.animate(withDuration: 3.0, delay: delay, options: [.repeat, .autoreverse], animations: {
            icon.transform = CGAffineTransform(rotationAngle: 0.1)
            icon.alpha = 0.6
        })
    }

    private func setupStoryCard() {
        storyCardView = UIView(frame: CGRect(x: 20, y: 60, width: view.bounds.width - 40, height: 200))
        storyCardView.backgroundColor = UIColor.white
        storyCardView.layer.cornerRadius = 15
        storyCardView.layer.shadowColor = UIColor.black.cgColor
        storyCardView.layer.shadowOpacity = 0.2
        storyCardView.layer.shadowOffset = CGSize(width: 0, height: 4)
        storyCardView.layer.shadowRadius = 8

        // Story image
        storyImageView = UIImageView(frame: CGRect(x: 20, y: 20, width: 120, height: 120))
        storyImageView.contentMode = .scaleAspectFill
        storyImageView.layer.cornerRadius = 10
        storyImageView.clipsToBounds = true
        storyImageView.backgroundColor = UIColor.systemGray6
        storyCardView.addSubview(storyImageView)

        // Story text
        storyTextLabel = UILabel(frame: CGRect(x: storyImageView.frame.maxX + 20, y: 20, width: storyCardView.bounds.width - storyImageView.frame.maxX - 40, height: 100))
        storyTextLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        storyTextLabel.textColor = UIColor(named: "PastelBlue")
        storyTextLabel.numberOfLines = 0
        storyTextLabel.adjustsFontSizeToFitWidth = true
        storyTextLabel.minimumScaleFactor = 0.8
        storyCardView.addSubview(storyTextLabel)

        // Play story button
        playStoryButton = UIButton(frame: CGRect(x: storyImageView.frame.maxX + 20, y: storyTextLabel.frame.maxY + 10, width: 120, height: 40))
        playStoryButton.setTitle("📖 Listen to Story", for: .normal)
        playStoryButton.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .bold)
        playStoryButton.backgroundColor = UIColor(named: "PastelGreen")
        playStoryButton.layer.cornerRadius = 8
        playStoryButton.addTarget(self, action: #selector(playStory), for: .touchUpInside)
        storyCardView.addSubview(playStoryButton)

        view.addSubview(storyCardView)
    }

    private func setupQuestionArea() {
        questionView = UIView(frame: CGRect(x: 20, y: storyCardView.frame.maxY + 30, width: view.bounds.width - 40, height: 180))
        questionView.backgroundColor = UIColor.white.withAlphaComponent(0.9)
        questionView.layer.cornerRadius = 15
        questionView.layer.shadowColor = UIColor.black.cgColor
        questionView.layer.shadowOpacity = 0.2
        questionView.layer.shadowOffset = CGSize(width: 0, height: 4)
        questionView.layer.shadowRadius = 8
        questionView.isHidden = true // Initially hidden

        // Question label
        questionLabel = UILabel(frame: CGRect(x: 20, y: 20, width: questionView.bounds.width - 40, height: 60))
        questionLabel.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        questionLabel.textColor = UIColor(named: "PastelBlue")
        questionLabel.textAlignment = .center
        questionLabel.numberOfLines = 0
        questionLabel.adjustsFontSizeToFitWidth = true
        questionLabel.minimumScaleFactor = 0.8
        questionView.addSubview(questionLabel)

        // Answer buttons (3 options)
        let buttonWidth: CGFloat = 100
        let buttonHeight: CGFloat = 50
        let spacing: CGFloat = 10
        let startY: CGFloat = questionLabel.frame.maxY + 20

        for i in 0..<3 {
            let row = i / 2
            let col = i % 2
            let x = 20 + CGFloat(col) * (buttonWidth + spacing)
            let y = startY + CGFloat(row) * (buttonHeight + spacing)

            let button = UIButton(frame: CGRect(x: x, y: y, width: buttonWidth, height: buttonHeight))
            button.backgroundColor = UIColor(named: "PastelGreen")
            button.layer.cornerRadius = 10
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOpacity = 0.2
            button.layer.shadowOffset = CGSize(width: 0, height: 2)
            button.layer.shadowRadius = 4
            button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .bold)
            button.titleLabel?.numberOfLines = 2
            button.titleLabel?.textAlignment = .center
            button.addTarget(self, action: #selector(answerSelected(_:)), for: .touchUpInside)
            button.tag = i

            answerButtons.append(button)
            questionView.addSubview(button)
        }

        view.addSubview(questionView)
    }

    private func setupProgressAndControls() {
        // Progress view
        progressView = UIProgressView(frame: CGRect(x: 20, y: questionView.frame.maxY + 20, width: view.bounds.width - 40, height: 4))
        progressView.progressTintColor = UIColor(named: "PastelPurple")
        progressView.trackTintColor = UIColor.systemGray4
        progressView.progress = 0.0
        view.addSubview(progressView)

        // Score label
        scoreLabel = UILabel(frame: CGRect(x: 20, y: progressView.frame.maxY + 10, width: view.bounds.width - 40, height: 30))
        scoreLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        scoreLabel.textColor = UIColor.gray
        scoreLabel.textAlignment = .center
        view.addSubview(scoreLabel)

        // Next button (initially hidden)
        nextButton = UIButton(frame: CGRect(x: view.center.x - 50, y: scoreLabel.frame.maxY + 20, width: 100, height: 50))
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

        // Back button
        backButton = UIButton(frame: CGRect(x: 20, y: view.bounds.height - 80, width: 80, height: 40))
        backButton.setTitle("⬅️ Back", for: .normal)
        backButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        backButton.backgroundColor = UIColor.systemGray4
        backButton.layer.cornerRadius = 8
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        view.addSubview(backButton)
    }

    // MARK: - Game Logic
    private func startNewQuest() {
        currentQuestionIndex = 0
        correctAnswers = 0
        gameSession = DataManager.shared.startGameSession(activityType: "comprehension")
        currentStory = ComprehensionStory.sampleStories.randomElement()
        showStory()
    }

    private func showStory() {
        // Update story card
        storyTextLabel.text = currentStory.text
        storyImageView.image = UIImage(systemName: currentStory.imageName)

        // Animate story card entrance
        storyCardView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        storyCardView.alpha = 0

        UIView.animate(withDuration: 0.6, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.8, options: [], animations: {
            self.storyCardView.transform = .identity
            self.storyCardView.alpha = 1
        })

        // Update UI
        questionView.isHidden = true
        nextButton.isHidden = true
        updateProgress()

        // Speak introduction
        speak(text: "Let's read a story together! Tap the listen button to hear the story.", rate: 0.4)
    }

    @objc private func playStory() {
        // Animate button
        UIView.animate(withDuration: 0.2, animations: {
            self.playStoryButton.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.playStoryButton.transform = .identity
            }
        }

        // Speak the story
        speak(text: currentStory.text, rate: 0.4)

        // After story finishes, show first question
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            self.showQuestions()
        }
    }

    private func showQuestions() {
        questionView.isHidden = false

        // Animate question view entrance
        questionView.transform = CGAffineTransform(translationX: view.bounds.width, y: 0)
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.6, options: [], animations: {
            self.questionView.transform = .identity
        })

        // Show first question
        showCurrentQuestion()
    }

    private func showCurrentQuestion() {
        guard currentQuestionIndex < currentStory.questions.count else {
            endQuest()
            return
        }

        let question = currentStory.questions[currentQuestionIndex]

        // Update progress
        let progress = Float(currentQuestionIndex) / Float(currentStory.questions.count)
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

        nextButton.isHidden = true

        // Speak question
        speak(text: question.question, rate: 0.4)
    }

    @objc private func answerSelected(_ sender: UIButton) {
        let question = currentStory.questions[currentQuestionIndex]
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

            // Highlight correct answer
            let correctButton = answerButtons[question.correctAnswer]
            correctButton.backgroundColor = UIColor.systemGreen
            speak(text: "That's close! The correct answer is \(question.options[question.correctAnswer])", rate: 0.4)
            animateIncorrectAnswer(sender, correctButton: correctButton)
        }

        // Show next button after delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            self.nextButton.isHidden = false
        }
    }

    @objc private func nextQuestion() {
        currentQuestionIndex += 1
        showCurrentQuestion()
    }

    private func endQuest() {
        // Hide question elements
        questionView.isHidden = true
        nextButton.isHidden = true

        // Calculate score and stars
        let accuracy = Double(correctAnswers) / Double(currentStory.questions.count)
        let stars = Int32(accuracy * 4.0) // Max 4 stars for comprehension

        // Award stars
        DataManager.shared.updateStars(stars)

        // End session
        if let session = gameSession {
            DataManager.shared.endGameSession(session, starsEarned: stars, wordsPracticed: [], successRate: accuracy)
        }

        // Show completion
        showCompletionMessage(correctAnswers: correctAnswers, total: currentStory.questions.count, stars: stars)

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
        finishButton.addTarget(self, action: #selector(finishQuest), for: .touchUpInside)
        view.addSubview(finishButton)
    }

    private func showCompletionMessage(correctAnswers: Int, total: Int, stars: Int32) {
        let completionLabel = UILabel(frame: CGRect(x: 20, y: questionView.frame.minY, width: view.bounds.width - 40, height: 100))
        completionLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        completionLabel.textColor = UIColor(named: "PastelBlue")
        completionLabel.textAlignment = .center
        completionLabel.numberOfLines = 0
        completionLabel.adjustsFontSizeToFitWidth = true
        completionLabel.minimumScaleFactor = 0.8

        completionLabel.text = "Quest Complete!\nYou answered \(correctAnswers) out of \(total) questions correctly!\n🌟 Earned \(stars) stars! 🌟"

        view.addSubview(completionLabel)

        // Celebration animation
        showCelebrationAnimation()

        // Speak completion
        speak(text: "Congratulations! You completed the comprehension quest. You got \(correctAnswers) out of \(total) questions correct and earned \(stars) magic stars!", rate: 0.4)
    }

    private func showCelebrationAnimation() {
        // Star burst animation
        for i in 0..<12 {
            let star = createCelebrationStar()
            star.frame.origin = CGPoint(
                x: view.center.x,
                y: view.center.y
            )
            view.addSubview(star)

            let angle = Double(i) * 2 * .pi / 12
            let radius: CGFloat = 150

            UIView.animate(withDuration: 1.5, delay: Double(i) * 0.1, options: [.curveEaseOut], animations: {
                star.frame.origin = CGPoint(
                    x: self.view.center.x + cos(angle) * radius,
                    y: self.view.center.y + sin(angle) * radius
                )
                star.alpha = 0
                star.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
            }) { _ in
                star.removeFromSuperview()
            }
        }
    }

    private func createCelebrationStar() -> UIView {
        let starView = UIView(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
        starView.backgroundColor = UIColor.systemYellow
        starView.layer.cornerRadius = 10

        // Create star shape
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

    @objc private func finishQuest() {
        navigationController?.popViewController(animated: true)
    }

    @objc private func goBack() {
        navigationController?.popViewController(animated: true)
    }

    // MARK: - Animation Helpers
    private func animateCorrectAnswer(_ button: UIButton) {
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: [], animations: {
            button.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        })

        // Add success particles
        addSuccessParticles(to: button)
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

    private func addSuccessParticles(to view: UIView) {
        for _ in 0..<6 {
            let particle = UIView(frame: CGRect(x: 0, y: 0, width: 6, height: 6))
            particle.backgroundColor = UIColor.systemGreen
            particle.layer.cornerRadius = 3
            particle.center = view.center
            self.view.addSubview(particle)

            let randomX = CGFloat.random(in: -50...50)
            let randomY = CGFloat.random(in: -50...50)

            UIView.animate(withDuration: 1.0, delay: Double.random(in: 0...0.3), options: [], animations: {
                particle.center = CGPoint(x: view.center.x + randomX, y: view.center.y + randomY)
                particle.alpha = 0
                particle.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            }) { _ in
                particle.removeFromSuperview()
            }
        }
    }

    // MARK: - Helper Methods
    private func updateProgress() {
        scoreLabel.text = "Question \(currentQuestionIndex + 1) of \(currentStory.questions.count) • \(correctAnswers) correct"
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
        view.accessibilityLabel = "Comprehension Quest"
        view.accessibilityHint = "Answer questions about a story"

        storyCardView.accessibilityLabel = "Story card"
        storyCardView.accessibilityHint = "Contains the story to read"

        playStoryButton.accessibilityLabel = "Play story button"
        playStoryButton.accessibilityHint = "Tap to hear the story read aloud"

        questionView.accessibilityLabel = "Question area"
        questionView.accessibilityHint = "Contains comprehension questions"

        for (index, button) in answerButtons.enumerated() {
            button.accessibilityLabel = "Answer option \(index + 1)"
            button.accessibilityHint = "Tap to select this answer"
        }

        backButton.accessibilityLabel = "Back to adventure hub"
        backButton.accessibilityHint = "Return to the main menu"
    }
}

// MARK: - Comprehension Story Data Model
struct ComprehensionStory {
    let title: String
    let text: String
    let imageName: String
    let questions: [ComprehensionQuestion]

    static let sampleStories = [
        ComprehensionStory(
            title: "The Happy Dog",
            text: "Max is a happy dog. He likes to run in the park. His favorite toy is a red ball. Every day, Max plays with his friends. They chase the ball and jump over logs. Max is very tired at the end of the day, but he is always happy.",
            imageName: "dog.fill",
            questions: [
                ComprehensionQuestion(
                    question: "What does Max like to do in the park?",
                    options: ["sleep", "run", "eat"],
                    correctAnswer: 1
                ),
                ComprehensionQuestion(
                    question: "What color is Max's favorite toy?",
                    options: ["blue", "red", "green"],
                    correctAnswer: 1
                ),
                ComprehensionQuestion(
                    question: "How does Max feel at the end of the day?",
                    options: ["sad", "happy", "angry"],
                    correctAnswer: 1
                )
            ]
        ),
        ComprehensionStory(
            title: "The Little Bird",
            text: "A little bird lives in a tall tree. She has blue feathers and sings beautiful songs. Every morning, the bird flies to find food. She eats seeds and berries. At night, the bird sleeps in her nest with her babies. The nest is soft and warm.",
            imageName: "bird.fill",
            questions: [
                ComprehensionQuestion(
                    question: "Where does the bird live?",
                    options: ["in a house", "in a tree", "in a pond"],
                    correctAnswer: 1
                ),
                ComprehensionQuestion(
                    question: "What does the bird eat?",
                    options: ["fish", "seeds and berries", "cookies"],
                    correctAnswer: 1
                ),
                ComprehensionQuestion(
                    question: "What color are the bird's feathers?",
                    options: ["red", "blue", "yellow"],
                    correctAnswer: 1
                )
            ]
        )
    ]
}

struct ComprehensionQuestion {
    let question: String
    let options: [String]
    let correctAnswer: Int
}
