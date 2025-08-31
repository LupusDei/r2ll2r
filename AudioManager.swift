//
//  AudioManager.swift
//  ReadAdventure
//
//  Created by AI Assistant
//  Copyright © 2024 ReadAdventure. All rights reserved.
//

import AVFoundation
import AudioToolbox

class AudioManager {
    static let shared = AudioManager()

    private let speechSynthesizer = AVSpeechSynthesizer()
    private var audioPlayer: AVAudioPlayer?

    private init() {
        configureAudioSession()
    }

    // MARK: - Audio Session Configuration
    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers, .duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to configure audio session: \(error)")
        }
    }

    // MARK: - Speech Synthesis
    func speak(_ text: String, rate: Float = 0.5, pitch: Float = 1.2, completion: (() -> Void)? = nil) {
        // Stop any ongoing speech
        speechSynthesizer.stopSpeaking(at: .immediate)

        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        utterance.pitchMultiplier = pitch
        utterance.volume = 0.8

        // Set completion handler
        if let completion = completion {
            utterance.postUtteranceDelay = 0.1
            // Note: AVSpeechSynthesizer doesn't have a direct completion handler
            // We'll use a timer as a workaround
            DispatchQueue.main.asyncAfter(deadline: .now() + estimatedSpeechDuration(for: text, rate: rate)) {
                completion()
            }
        }

        speechSynthesizer.speak(utterance)
    }

    func stopSpeaking() {
        speechSynthesizer.stopSpeaking(at: .immediate)
    }

    private func estimatedSpeechDuration(for text: String, rate: Float) -> TimeInterval {
        // Rough estimation: average speaking rate is about 150 words per minute
        let wordsPerMinute: Double = 150
        let wordCount = Double(text.split(separator: " ").count)
        let duration = (wordCount / wordsPerMinute) * 60.0

        // Adjust for rate (0.5 is normal speed, lower is slower)
        return duration / Double(rate)
    }

    // MARK: - Sound Effects
    func playSoundEffect(_ effect: SoundEffect) {
        switch effect {
        case .buttonPress:
            AudioServicesPlaySystemSound(1104)
        case .success:
            AudioServicesPlaySystemSound(1054)
        case .error:
            AudioServicesPlaySystemSound(1053)
        case .celebration:
            AudioServicesPlaySystemSound(1025)
        case .pop:
            AudioServicesPlaySystemSound(1104)
        case .custom(let systemSoundID):
            AudioServicesPlaySystemSound(systemSoundID)
        }
    }

    func playHapticFeedback(_ style: HapticStyle) {
        switch style {
        case .light:
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
        case .medium:
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.impactOccurred()
        case .heavy:
            let generator = UIImpactFeedbackGenerator(style: .heavy)
            generator.impactOccurred()
        case .success:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        case .warning:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.warning)
        case .error:
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.error)
        }
    }

    // MARK: - Phoneme Sounds
    func speakPhoneme(_ phoneme: String, isLetterName: Bool = false) {
        var text: String
        if isLetterName {
            text = phoneme
        } else {
            // Convert phoneme notation to spoken sound
            text = phonemeToSpeech(phoneme)
        }

        speak(text, rate: 0.3, pitch: 1.1)
    }

    private func phonemeToSpeech(_ phoneme: String) -> String {
        // Convert IPA-style phonemes to approximate spoken descriptions
        let phonemeMap: [String: String] = [
            "/a/": "ah",
            "/e/": "eh",
            "/i/": "ee",
            "/o/": "oh",
            "/u/": "oo",
            "/b/": "buh",
            "/d/": "duh",
            "/f/": "fuh",
            "/g/": "guh",
            "/h/": "huh",
            "/j/": "juh",
            "/k/": "kuh",
            "/l/": "luh",
            "/m/": "muh",
            "/n/": "nuh",
            "/p/": "puh",
            "/r/": "ruh",
            "/s/": "suh",
            "/t/": "tuh",
            "/v/": "vuh",
            "/w/": "wuh",
            "/y/": "yuh",
            "/z/": "zuh"
        ]

        return phonemeMap[phoneme] ?? phoneme
    }
}

// MARK: - Enums
enum SoundEffect {
    case buttonPress
    case success
    case error
    case celebration
    case pop
    case custom(SystemSoundID)
}

enum HapticStyle {
    case light
    case medium
    case heavy
    case success
    case warning
    case error
}

// MARK: - Animation Helpers
class AnimationHelper {

    static func bounceAnimation(for view: UIView, completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.1, animations: {
            view.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }) { _ in
            UIView.animate(withDuration: 0.1, animations: {
                view.transform = .identity
            }) { _ in
                completion?()
            }
        }
    }

    static func fadeInAnimation(for view: UIView, duration: TimeInterval = 0.3, completion: (() -> Void)? = nil) {
        view.alpha = 0
        UIView.animate(withDuration: duration, animations: {
            view.alpha = 1
        }) { _ in
            completion?()
        }
    }

    static func slideInFromBottom(for view: UIView, duration: TimeInterval = 0.3, completion: (() -> Void)? = nil) {
        let originalFrame = view.frame
        view.frame = CGRect(x: originalFrame.minX, y: view.superview?.bounds.height ?? 0, width: originalFrame.width, height: originalFrame.height)

        UIView.animate(withDuration: duration, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: [], animations: {
            view.frame = originalFrame
        }) { _ in
            completion?()
        }
    }

    static func pulseAnimation(for view: UIView, repeatCount: Int = 1, completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: 0.3, delay: 0, options: [.autoreverse, .repeat], animations: {
            view.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
            view.alpha = 0.7
        }) { _ in
            view.transform = .identity
            view.alpha = 1.0
            completion?()
        }
    }

    static func shakeAnimation(for view: UIView, completion: (() -> Void)? = nil) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .linear)
        animation.duration = 0.6
        animation.values = [-20, 20, -20, 20, -10, 10, -5, 5, 0]
        view.layer.add(animation, forKey: "shake")
        view.layer.animationDelegate = view as? CAAnimationDelegate

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            completion?()
        }
    }

    static func sparkleEffect(at point: CGPoint, in view: UIView, completion: (() -> Void)? = nil) {
        for i in 0..<8 {
            let sparkle = UIView(frame: CGRect(x: 0, y: 0, width: 6, height: 6))
            sparkle.backgroundColor = .white
            sparkle.layer.cornerRadius = 3
            sparkle.center = point
            view.addSubview(sparkle)

            let angle = Double(i) * .pi * 2 / 8
            let radius: CGFloat = 50

            UIView.animate(withDuration: 0.8, delay: Double(i) * 0.05, options: [], animations: {
                sparkle.center = CGPoint(
                    x: point.x + cos(angle) * radius,
                    y: point.y + sin(angle) * radius
                )
                sparkle.alpha = 0
                sparkle.transform = CGAffineTransform(scaleX: 0.1, y: 0.1)
            }) { _ in
                sparkle.removeFromSuperview()
                if i == 7 {
                    completion?()
                }
            }
        }
    }
}

// MARK: - Accessibility Helpers
class AccessibilityHelper {

    static func setupLargeTapTargets(for buttons: [UIButton], minimumSize: CGSize = CGSize(width: 44, height: 44)) {
        for button in buttons {
            if button.bounds.size.width < minimumSize.width || button.bounds.size.height < minimumSize.height {
                // Add invisible padding for accessibility
                button.accessibilityFrame = button.frame.insetBy(dx: -10, dy: -10)
            }
        }
    }

    static func announceScreenChange(_ message: String) {
        UIAccessibility.post(notification: .screenChanged, argument: message)
    }

    static func announceAction(_ message: String) {
        UIAccessibility.post(notification: .announcement, argument: message)
    }
}
