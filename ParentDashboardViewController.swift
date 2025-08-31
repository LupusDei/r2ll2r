//
//  ParentDashboardViewController.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import UIKit

class ParentDashboardViewController: UIViewController {

    // MARK: - Properties
    private var passcodeView: UIView!
    private var passcodeLabel: UILabel!
    private var passcodeButtons: [UIButton] = []
    private var enteredPasscode = ""
    private let correctPasscode = "1234" // Simple default passcode

    // Dashboard UI
    private var dashboardScrollView: UIScrollView!
    private var progressSummaryView: UIView!
    private var wordProgressView: UIView!
    private var activityStatsView: UIView!
    private var settingsView: UIView!

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupPasscodeView()
        setupAccessibility()
    }

    // MARK: - Passcode UI
    private func setupPasscodeView() {
        view.backgroundColor = UIColor.black.withAlphaComponent(0.8)

        passcodeView = UIView(frame: CGRect(x: 40, y: view.center.y - 150, width: view.bounds.width - 80, height: 300))
        passcodeView.backgroundColor = UIColor.white
        passcodeView.layer.cornerRadius = 15
        passcodeView.layer.shadowColor = UIColor.black.cgColor
        passcodeView.layer.shadowOpacity = 0.3
        passcodeView.layer.shadowOffset = CGSize(width: 0, height: 4)
        passcodeView.layer.shadowRadius = 8

        // Title
        let titleLabel = UILabel(frame: CGRect(x: 20, y: 20, width: passcodeView.bounds.width - 40, height: 30))
        titleLabel.text = "Parent Access"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        titleLabel.textColor = UIColor(named: "PastelBlue")
        titleLabel.textAlignment = .center
        passcodeView.addSubview(titleLabel)

        // Passcode label
        passcodeLabel = UILabel(frame: CGRect(x: 20, y: titleLabel.frame.maxY + 20, width: passcodeView.bounds.width - 40, height: 40))
        passcodeLabel.text = "Enter Passcode: "
        passcodeLabel.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        passcodeLabel.textColor = UIColor.gray
        passcodeLabel.textAlignment = .center
        passcodeView.addSubview(passcodeLabel)

        // Number pad
        setupNumberPad()

        // Cancel button
        let cancelButton = UIButton(frame: CGRect(x: 20, y: passcodeView.bounds.height - 60, width: 80, height: 40))
        cancelButton.setTitle("Cancel", for: .normal)
        cancelButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        cancelButton.backgroundColor = UIColor.systemGray4
        cancelButton.layer.cornerRadius = 8
        cancelButton.addTarget(self, action: #selector(cancelPasscode), for: .touchUpInside)
        passcodeView.addSubview(cancelButton)

        view.addSubview(passcodeView)
    }

    private func setupNumberPad() {
        let buttonSize: CGFloat = 60
        let spacing: CGFloat = 15
        let startY: CGFloat = passcodeLabel.frame.maxY + 30

        for i in 0..<12 {
            let row = i / 3
            let col = i % 3
            let x = 20 + CGFloat(col) * (buttonSize + spacing)
            let y = startY + CGFloat(row) * (buttonSize + spacing)

            let button = UIButton(frame: CGRect(x: x, y: y, width: buttonSize, height: buttonSize))
            button.backgroundColor = UIColor(named: "PastelGreen")
            button.layer.cornerRadius = buttonSize / 2
            button.layer.shadowColor = UIColor.black.cgColor
            button.layer.shadowOpacity = 0.2
            button.layer.shadowOffset = CGSize(width: 0, height: 2)
            button.layer.shadowRadius = 4
            button.titleLabel?.font = UIFont.systemFont(ofSize: 24, weight: .bold)

            if i < 9 {
                button.setTitle("\(i + 1)", for: .normal)
                button.tag = i + 1
            } else if i == 9 {
                button.setTitle("0", for: .normal)
                button.tag = 0
            } else if i == 10 {
                // Clear button
                button.setTitle("⌫", for: .normal)
                button.backgroundColor = UIColor.systemOrange
                button.tag = -1
            } else {
                // Enter button
                button.setTitle("✓", for: .normal)
                button.backgroundColor = UIColor.systemBlue
                button.tag = -2
            }

            button.addTarget(self, action: #selector(passcodeButtonTapped(_:)), for: .touchUpInside)
            passcodeView.addSubview(button)
            passcodeButtons.append(button)
        }
    }

    // MARK: - Passcode Logic
    @objc private func passcodeButtonTapped(_ sender: UIButton) {
        switch sender.tag {
        case 0...9:
            // Number button
            if enteredPasscode.count < 4 {
                enteredPasscode += "\(sender.tag)"
                updatePasscodeDisplay()
            }
        case -1:
            // Clear button
            enteredPasscode = ""
            updatePasscodeDisplay()
        case -2:
            // Enter button
            checkPasscode()
        default:
            break
        }

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    private func updatePasscodeDisplay() {
        let dots = String(repeating: "•", count: enteredPasscode.count)
        passcodeLabel.text = "Enter Passcode: \(dots)"
    }

    private func checkPasscode() {
        if enteredPasscode == correctPasscode {
            showDashboard()
        } else {
            // Wrong passcode
            passcodeLabel.text = "Incorrect Passcode"
            passcodeLabel.textColor = UIColor.systemRed

            // Shake animation
            let shakeAnimation = CAKeyframeAnimation(keyPath: "transform.translation.x")
            shakeAnimation.timingFunction = CAMediaTimingFunction(name: .linear)
            shakeAnimation.duration = 0.6
            shakeAnimation.values = [-20, 20, -20, 20, -10, 10, -5, 5, 0]
            passcodeView.layer.add(shakeAnimation, forKey: "shake")

            enteredPasscode = ""

            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.passcodeLabel.text = "Enter Passcode: "
                self.passcodeLabel.textColor = UIColor.gray
            }
        }
    }

    @objc private func cancelPasscode() {
        dismiss(animated: true, completion: nil)
    }

    // MARK: - Dashboard UI
    private func showDashboard() {
        // Hide passcode view
        UIView.animate(withDuration: 0.3, animations: {
            self.passcodeView.alpha = 0
            self.passcodeView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }) { _ in
            self.passcodeView.removeFromSuperview()
            self.setupDashboard()
        }
    }

    private func setupDashboard() {
        view.backgroundColor = UIColor(named: "PastelYellow")

        // Scroll view for dashboard content
        dashboardScrollView = UIScrollView(frame: view.bounds)
        dashboardScrollView.backgroundColor = .clear
        view.addSubview(dashboardScrollView)

        var currentY: CGFloat = 20

        // Progress summary
        progressSummaryView = createProgressSummaryView()
        progressSummaryView.frame.origin.y = currentY
        dashboardScrollView.addSubview(progressSummaryView)
        currentY += progressSummaryView.frame.height + 20

        // Word progress
        wordProgressView = createWordProgressView()
        wordProgressView.frame.origin.y = currentY
        dashboardScrollView.addSubview(wordProgressView)
        currentY += wordProgressView.frame.height + 20

        // Activity stats
        activityStatsView = createActivityStatsView()
        activityStatsView.frame.origin.y = currentY
        dashboardScrollView.addSubview(activityStatsView)
        currentY += activityStatsView.frame.height + 20

        // Settings
        settingsView = createSettingsView()
        settingsView.frame.origin.y = currentY
        dashboardScrollView.addSubview(settingsView)
        currentY += settingsView.frame.height + 20

        // Set content size
        dashboardScrollView.contentSize = CGSize(width: view.bounds.width, height: currentY + 100)

        // Back button
        let backButton = UIButton(frame: CGRect(x: 20, y: view.bounds.height - 80, width: 80, height: 40))
        backButton.setTitle("⬅️ Back", for: .normal)
        backButton.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        backButton.backgroundColor = UIColor.systemGray4
        backButton.layer.cornerRadius = 8
        backButton.addTarget(self, action: #selector(goBack), for: .touchUpInside)
        view.addSubview(backButton)
    }

    private func createProgressSummaryView() -> UIView {
        let summaryView = UIView(frame: CGRect(x: 20, y: 0, width: view.bounds.width - 40, height: 150))
        summaryView.backgroundColor = UIColor.white
        summaryView.layer.cornerRadius = 15
        summaryView.layer.shadowColor = UIColor.black.cgColor
        summaryView.layer.shadowOpacity = 0.2
        summaryView.layer.shadowOffset = CGSize(width: 0, height: 4)
        summaryView.layer.shadowRadius = 8

        // Title
        let titleLabel = UILabel(frame: CGRect(x: 20, y: 15, width: summaryView.bounds.width - 40, height: 25))
        titleLabel.text = "📊 Progress Summary"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = UIColor(named: "PastelBlue")
        summaryView.addSubview(titleLabel)

        // Get progress data
        let progress = DataManager.shared.getChildProgress()

        // Stars collected
        let starsLabel = UILabel(frame: CGRect(x: 20, y: titleLabel.frame.maxY + 15, width: summaryView.bounds.width - 40, height: 20))
        starsLabel.text = "🌟 Total Stars: \(progress.totalStars)"
        starsLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        starsLabel.textColor = UIColor.gray
        summaryView.addSubview(starsLabel)

        // Words learned
        let wordsLabel = UILabel(frame: CGRect(x: 20, y: starsLabel.frame.maxY + 10, width: summaryView.bounds.width - 40, height: 20))
        wordsLabel.text = "📚 Words Learned: \(progress.wordsLearned.count)"
        wordsLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        wordsLabel.textColor = UIColor.gray
        summaryView.addSubview(wordsLabel)

        // Current streak
        let streakLabel = UILabel(frame: CGRect(x: 20, y: wordsLabel.frame.maxY + 10, width: summaryView.bounds.width - 40, height: 20))
        streakLabel.text = "🔥 Current Streak: \(progress.currentStreak) days"
        streakLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        streakLabel.textColor = UIColor.gray
        summaryView.addSubview(streakLabel)

        return summaryView
    }

    private func createWordProgressView() -> UIView {
        let progressView = UIView(frame: CGRect(x: 20, y: 0, width: view.bounds.width - 40, height: 200))
        progressView.backgroundColor = UIColor.white
        progressView.layer.cornerRadius = 15
        progressView.layer.shadowColor = UIColor.black.cgColor
        progressView.layer.shadowOpacity = 0.2
        progressView.layer.shadowOffset = CGSize(width: 0, height: 4)
        progressView.layer.shadowRadius = 8

        // Title
        let titleLabel = UILabel(frame: CGRect(x: 20, y: 15, width: progressView.bounds.width - 40, height: 25))
        titleLabel.text = "📝 Word Mastery Progress"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = UIColor(named: "PastelBlue")
        progressView.addSubview(titleLabel)

        // Word list (scrollable)
        let wordListView = UIView(frame: CGRect(x: 20, y: titleLabel.frame.maxY + 10, width: progressView.bounds.width - 40, height: 140))
        wordListView.backgroundColor = UIColor.systemGray6.withAlphaComponent(0.5)
        wordListView.layer.cornerRadius = 10

        let progress = DataManager.shared.getChildProgress()
        var wordText = "Learned Words:\n"

        if progress.wordsLearned.isEmpty {
            wordText += "No words learned yet"
        } else {
            for (index, word) in progress.wordsLearned.enumerated() {
                wordText += word
                if index < progress.wordsLearned.count - 1 {
                    wordText += ", "
                }
                if (index + 1) % 5 == 0 {
                    wordText += "\n"
                }
            }
        }

        let wordLabel = UILabel(frame: CGRect(x: 10, y: 10, width: wordListView.bounds.width - 20, height: wordListView.bounds.height - 20))
        wordLabel.text = wordText
        wordLabel.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        wordLabel.textColor = UIColor.darkGray
        wordLabel.numberOfLines = 0
        wordLabel.adjustsFontSizeToFitWidth = true
        wordLabel.minimumScaleFactor = 0.8
        wordListView.addSubview(wordLabel)

        progressView.addSubview(wordListView)

        return progressView
    }

    private func createActivityStatsView() -> UIView {
        let statsView = UIView(frame: CGRect(x: 20, y: 0, width: view.bounds.width - 40, height: 180))
        statsView.backgroundColor = UIColor.white
        statsView.layer.cornerRadius = 15
        statsView.layer.shadowColor = UIColor.black.cgColor
        statsView.layer.shadowOpacity = 0.2
        statsView.layer.shadowOffset = CGSize(width: 0, height: 4)
        statsView.layer.shadowRadius = 8

        // Title
        let titleLabel = UILabel(frame: CGRect(x: 20, y: 15, width: statsView.bounds.width - 40, height: 25))
        titleLabel.text = "🎯 Activity Statistics"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = UIColor(named: "PastelBlue")
        statsView.addSubview(titleLabel)

        // Activity buttons with stats
        let activities = ["Story Builder", "Sound Games", "Word Hunt", "Story Quests"]
        let activityIcons = ["book.fill", "waveform", "magnifyingglass", "questionmark.circle.fill"]

        for (index, activity) in activities.enumerated() {
            let button = UIButton(frame: CGRect(
                x: 20 + CGFloat(index % 2) * (statsView.bounds.width / 2 - 10),
                y: titleLabel.frame.maxY + 15 + CGFloat(index / 2) * 60,
                width: statsView.bounds.width / 2 - 30,
                height: 50
            ))

            button.backgroundColor = UIColor(named: "PastelGreen")
            button.layer.cornerRadius = 10
            button.setTitle("\(activity): 0 sessions", for: .normal)
            button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .medium)
            button.titleLabel?.numberOfLines = 2
            button.titleLabel?.textAlignment = .center
            button.setImage(UIImage(systemName: activityIcons[index]), for: .normal)
            button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -10, bottom: 0, right: 0)
            button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 0)

            statsView.addSubview(button)
        }

        return statsView
    }

    private func createSettingsView() -> UIView {
        let settingsContainer = UIView(frame: CGRect(x: 20, y: 0, width: view.bounds.width - 40, height: 200))
        settingsContainer.backgroundColor = UIColor.white
        settingsContainer.layer.cornerRadius = 15
        settingsContainer.layer.shadowColor = UIColor.black.cgColor
        settingsContainer.layer.shadowOpacity = 0.2
        settingsContainer.layer.shadowOffset = CGSize(width: 0, height: 4)
        settingsContainer.layer.shadowRadius = 8

        // Title
        let titleLabel = UILabel(frame: CGRect(x: 20, y: 15, width: settingsContainer.bounds.width - 40, height: 25))
        titleLabel.text = "⚙️ Settings & Options"
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = UIColor(named: "PastelBlue")
        settingsContainer.addSubview(titleLabel)

        // Settings options
        let settings = [
            ("Reset Progress", "arrow.clockwise"),
            ("Change Passcode", "lock.rotation"),
            ("About Read Adventure", "info.circle"),
            ("Help & Support", "questionmark.circle")
        ]

        for (index, setting) in settings.enumerated() {
            let button = UIButton(frame: CGRect(
                x: 20,
                y: titleLabel.frame.maxY + 15 + CGFloat(index) * 35,
                width: settingsContainer.bounds.width - 40,
                height: 30
            ))

            button.setTitle(setting.0, for: .normal)
            button.setTitleColor(UIColor.gray, for: .normal)
            button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
            button.setImage(UIImage(systemName: setting.1), for: .normal)
            button.imageEdgeInsets = UIEdgeInsets(top: 0, left: -10, bottom: 0, right: 0)
            button.titleEdgeInsets = UIEdgeInsets(top: 0, left: 10, bottom: 0, right: 0)
            button.contentHorizontalAlignment = .left
            button.addTarget(self, action: #selector(settingTapped(_:)), for: .touchUpInside)
            button.tag = index

            settingsContainer.addSubview(button)
        }

        return settingsContainer
    }

    // MARK: - Actions
    @objc private func settingTapped(_ sender: UIButton) {
        switch sender.tag {
        case 0:
            // Reset Progress
            showResetConfirmation()
        case 1:
            // Change Passcode
            showChangePasscode()
        case 2:
            // About
            showAbout()
        case 3:
            // Help
            showHelp()
        default:
            break
        }
    }

    private func showResetConfirmation() {
        let alert = UIAlertController(
            title: "Reset Progress",
            message: "This will permanently delete all progress data. Are you sure?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Reset", style: .destructive) { _ in
            DataManager.shared.resetAllProgress()
            self.showDashboard() // Refresh dashboard
        })

        present(alert, animated: true)
    }

    private func showChangePasscode() {
        let alert = UIAlertController(
            title: "Change Passcode",
            message: "Enter new 4-digit passcode",
            preferredStyle: .alert
        )

        alert.addTextField { textField in
            textField.keyboardType = .numberPad
            textField.placeholder = "New passcode"
            textField.isSecureTextEntry = true
        }

        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Change", style: .default) { _ in
            if let newPasscode = alert.textFields?.first?.text, newPasscode.count == 4 {
                // In a real app, this would be stored securely
                print("Passcode changed to: \(newPasscode)")
            }
        })

        present(alert, animated: true)
    }

    private func showAbout() {
        let alert = UIAlertController(
            title: "About Read Adventure",
            message: "Read Adventure is designed to help 4-5 year old children learn to read through engaging, evidence-based activities.\n\nVersion 1.0\n© 2024 ReadAdventure",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    private func showHelp() {
        let alert = UIAlertController(
            title: "Help & Support",
            message: "For support or questions about Read Adventure, please contact our support team.\n\nFeatures:\n• Interactive Story Builder\n• Phoneme Matching Games\n• Sight Word Scavenger\n• Comprehension Quests\n\nAll activities are designed for children aged 4-5.",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }

    @objc private func goBack() {
        dismiss(animated: true, completion: nil)
    }

    // MARK: - Accessibility
    private func setupAccessibility() {
        view.accessibilityLabel = "Parent Dashboard"
        view.accessibilityHint = "Access progress reports and settings"
    }
}
